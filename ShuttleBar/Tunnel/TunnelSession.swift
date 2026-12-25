import Foundation
import Darwin

/// Un tunnel sshuttle in esecuzione (o da avviare) per un profilo.
@MainActor
final class TunnelSession: ObservableObject, Identifiable {
    enum State: Equatable {
        case stopped
        case starting
        case connected(since: Date)
        /// In attesa di riprovare dopo una caduta.
        case retrying(at: Date, attempt: Int, reason: String)
        /// Errore che richiede un intervento (credenziali, permessi, configurazione).
        case failed(String)

        var isActive: Bool {
            switch self {
            case .stopped, .failed: return false
            default: return true
            }
        }
    }

    /// Esito di un avvio fallito, per decidere se riprovare.
    enum Failure {
        case permissions, authentication, hostKey, configuration(String), transient(String)
    }

    let id: UUID
    @Published private(set) var state: State = .stopped
    @Published private(set) var log: [String] = []
    @Published private(set) var lastFailure: Failure?

    /// L'utente ha appena acceso (o riprovato) il tunnel: se il tentativo non riesce, si apre il registro.
    var openLogOnFailure = false
    /// Chiamato a ogni cambio di stato (aggiorna icona e notifiche).
    var onStateChange: ((TunnelSession, State, State) -> Void)?
    /// Dice se il Mac ha una rete (per spiegare le cadute dopo il risveglio o senza Wi-Fi).
    var isNetworkAvailable: () -> Bool = { true }

    private var process: Process?
    private var profile: TunnelProfile?
    private var sshuttlePath: String?
    private var stopRequested = false
    private var attempt = 0
    private var retryTask: Task<Void, Never>?
    private var partialLine = ""
    /// Righe prodotte dal tentativo in corso: l'errore si decide solo su queste,
    /// non sui messaggi dei tentativi precedenti.
    private var runLines: [String] = []
    /// Il tentativo in corso è arrivato a collegarsi (quindi il firewall funzionava).
    private var runConnected = false
    private static let maxLogLines = 500
    private static let backoff: [TimeInterval] = [3, 5, 10, 20, 30, 60]

    init(id: UUID) {
        self.id = id
    }

    var pid: Int32? { process?.isRunning == true ? process?.processIdentifier : nil }

    /// Configurazione con cui è stato avviato il tunnel (per capire se va riavviato dopo una modifica).
    var runningProfile: TunnelProfile? { state.isActive ? profile : nil }

    private func setState(_ new: State) {
        let old = state
        guard old != new else { return }
        state = new
        onStateChange?(self, old, new)
    }

    // MARK: - Avvio e arresto

    func start(profile: TunnelProfile, sshuttlePath: String) {
        retryTask?.cancel()
        retryTask = nil
        self.profile = profile
        self.sshuttlePath = sshuttlePath
        stopRequested = false
        if process?.isRunning == true { return }
        launch()
    }

    /// Ferma il tunnel su richiesta dell'utente (nessuna riconnessione).
    func stop() {
        stopRequested = true
        retryTask?.cancel()
        retryTask = nil
        attempt = 0
        if let process, process.isRunning {
            appendLog("— " + String(localized: "Arresto richiesto"))
            process.interrupt() // SIGINT: sshuttle ripristina il firewall ed esce
            let p = process
            DispatchQueue.main.asyncAfter(deadline: .now() + 4) {
                if p.isRunning { kill(p.processIdentifier, SIGTERM) }
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 8) {
                if p.isRunning { kill(p.processIdentifier, SIGKILL) }
            }
        } else {
            setState(.stopped)
        }
    }

    /// Ferma subito il processo e aspetta (al massimo `timeout`) che esca. Usato alla chiusura dell'app.
    func terminateAndWait(timeout: TimeInterval) {
        stopRequested = true
        retryTask?.cancel()
        guard let process, process.isRunning else { return }
        process.interrupt()
        let deadline = Date().addingTimeInterval(timeout)
        while process.isRunning && Date() < deadline {
            RunLoop.current.run(until: Date().addingTimeInterval(0.05))
        }
        if process.isRunning { kill(process.processIdentifier, SIGTERM) }
    }

    /// Segna un errore di configurazione senza avviare il processo.
    func markFailed(_ message: String) {
        lastFailure = .configuration(message)
        appendLog("— " + message)
        setState(.failed(message))
    }

    /// Riprova subito (es. quando torna la rete).
    func retryNowIfWaiting() {
        guard case .retrying = state else { return }
        retryTask?.cancel()
        retryTask = nil
        launch()
    }

    private func launch() {
        guard let profile, let sshuttlePath else { return }
        partialLine = ""
        runLines = []
        runConnected = false
        lastFailure = nil
        setState(.starting)

        let process = Process()
        process.executableURL = URL(fileURLWithPath: sshuttlePath)
        process.arguments = profile.sshuttleArguments()
        var env = SshuttleEnvironment.processEnvironment()
        switch profile.auth {
        case .password:
            // ssh chiede la password a ShuttleBar stessa, che la legge dal Portachiavi.
            env["SSH_ASKPASS"] = Bundle.main.executablePath
            env["SSH_ASKPASS_REQUIRE"] = "force"
            env["DISPLAY"] = env["DISPLAY"] ?? ":0"
            env[AskPass.environmentKey] = profile.id.uuidString
        case .key:
            env["SSH_ASKPASS_REQUIRE"] = "never"
        }
        process.environment = env
        process.standardInput = FileHandle.nullDevice

        let pipe = Pipe()
        process.standardOutput = pipe
        process.standardError = pipe
        pipe.fileHandleForReading.readabilityHandler = { [weak self] handle in
            let data = handle.availableData
            guard !data.isEmpty else {
                handle.readabilityHandler = nil
                return
            }
            let text = String(decoding: data, as: UTF8.self)
            Task { @MainActor in self?.consume(text) }
        }
        process.terminationHandler = { [weak self] p in
            let status = p.terminationStatus
            Task { @MainActor in self?.processDidExit(p, status: status) }
        }

        appendLog("$ sshuttle " + profile.sshuttleArguments().map(ShellWords.quote).joined(separator: " "))
        do {
            try process.run()
            self.process = process
            PIDRegistry.record(process.processIdentifier, for: id)
        } catch {
            appendLog(error.localizedDescription)
            finishWithFailure(.configuration(String(localized: "Impossibile avviare sshuttle: \(error.localizedDescription)")))
        }
    }

    // MARK: - Output di sshuttle

    private func consume(_ text: String) {
        let combined = partialLine + text
        var lines = combined.components(separatedBy: "\n")
        partialLine = lines.removeLast()
        for raw in lines {
            let line = raw.trimmingCharacters(in: .whitespacesAndNewlines)
            guard !line.isEmpty else { continue }
            appendLog(line)
            runLines.append(line)
            if runLines.count > 200 { runLines.removeFirst(runLines.count - 200) }
            if line.contains("Connected to server") {
                runConnected = true
                attempt = 0
                setState(.connected(since: Date()))
            }
        }
    }

    private func appendLog(_ line: String) {
        let stamp = Date().formatted(date: .omitted, time: .standard)
        log.append("[\(stamp)] \(line)")
        if log.count > Self.maxLogLines { log.removeFirst(log.count - Self.maxLogLines) }
    }

    func clearLog() { log.removeAll() }

    // MARK: - Uscita del processo

    private func processDidExit(_ exited: Process, status: Int32) {
        guard exited === process else { return }
        if !partialLine.isEmpty { consume("\n") }
        process = nil
        PIDRegistry.remove(for: id)
        appendLog("— " + String(localized: "sshuttle terminato (codice \(status))"))

        if stopRequested {
            setState(.stopped)
            return
        }
        var failure = Self.classify(runLines.suffix(40), connected: runConnected)
        if case .transient = failure, !isNetworkAvailable() {
            failure = .transient(String(localized: "Rete non disponibile: riconnessione appena torna la rete."))
        }
        guard case .permissions = failure, let path = sshuttlePath else {
            finishWithFailure(failure)
            return
        }
        // Prima di fermarsi per "permessi", verifica che il permesso manchi davvero:
        // se la regola sudoers funziona, è stata solo una caduta e si riprova.
        Task { [weak self] in
            let status = await Task.detached(priority: .userInitiated) {
                SshuttleEnvironment.status(sshuttle: path)
            }.value
            guard let self, !self.stopRequested, self.process == nil else { return }
            if status == .ready {
                self.appendLog("— " + String(localized: "Il permesso di amministratore è valido: nuovo tentativo."))
                self.finishWithFailure(.transient(String(localized: "Connessione interrotta.")))
            } else {
                self.finishWithFailure(.permissions)
            }
        }
    }

    private func finishWithFailure(_ failure: Failure) {
        lastFailure = failure
        let retryable: Bool
        let message: String
        switch failure {
        case .permissions:
            retryable = false
            message = String(localized: "Permessi di amministratore non configurati per sshuttle.")
        case .authentication:
            retryable = false
            message = String(localized: "Accesso SSH rifiutato: controlla utente, chiave o password.")
        case .hostKey:
            retryable = false
            message = String(localized: "La chiave del server è cambiata: verifica ~/.ssh/known_hosts.")
        case .configuration(let text):
            retryable = false
            message = text
        case .transient(let text):
            retryable = true
            message = text
        }

        guard retryable, profile?.autoReconnect == true, !stopRequested else {
            setState(.failed(message))
            return
        }
        let delay = Self.backoff[min(attempt, Self.backoff.count - 1)]
        attempt += 1
        let when = Date().addingTimeInterval(delay)
        setState(.retrying(at: when, attempt: attempt, reason: message))
        retryTask = Task { [weak self] in
            try? await Task.sleep(for: .seconds(delay))
            guard !Task.isCancelled, let self, !self.stopRequested else { return }
            self.retryTask = nil
            self.launch()
        }
    }

    /// Interpreta le ultime righe di log per capire perché sshuttle è uscito.
    /// `connected`: il tentativo era arrivato a collegarsi, quindi il firewall (e il permesso) funzionava.
    nonisolated static func classify(_ lines: ArraySlice<String>, connected: Bool = false) -> Failure {
        let text = lines.joined(separator: "\n")
        func has(_ s: String) -> Bool { text.localizedCaseInsensitiveContains(s) }

        // Solo i messaggi che indicano davvero un permesso mancante: un semplice avviso di sudo
        // (es. "sudo: unable to resolve host" senza rete) non lo è.
        if !connected && (has("sudo: a password is required") || has("sudo: a terminal is required")
            || has("is not allowed to execute") || has("with elevated privileges were failed")
            || has("must have root privileges")) {
            return .permissions
        }
        if has("Permission denied (") || has("Too many authentication failures") {
            return .authentication
        }
        if has("REMOTE HOST IDENTIFICATION HAS CHANGED") || has("Host key verification failed") {
            return .hostKey
        }
        if has("usage: sshuttle") || has("error: argument") || has("unrecognized arguments") {
            return .configuration(String(localized: "Opzioni di sshuttle non valide: controlla la configurazione."))
        }
        if has("python") && has("not found") {
            return .configuration(String(localized: "Sul server manca Python, necessario a sshuttle."))
        }
        if has("Could not resolve hostname") {
            return .transient(String(localized: "Server non raggiungibile (nome non risolto)."))
        }
        if has("Connection refused") {
            return .transient(String(localized: "Connessione rifiutata dal server."))
        }
        if has("timed out") || has("Network is unreachable") || has("No route to host") || has("Host is down")
            || has("not responding") {
            return .transient(String(localized: "Server non raggiungibile."))
        }
        if has("Broken pipe") || has("Connection reset") || has("Connection closed")
            || has("connection abort") || has("server died") {
            return .transient(String(localized: "Connessione interrotta."))
        }
        return .transient(String(localized: "Connessione interrotta."))
    }
}

// MARK: - Processi lasciati attivi

/// Ricorda i PID dei processi sshuttle avviati, per chiudere quelli rimasti orfani
/// se l'app è stata terminata in modo brusco.
enum PIDRegistry {
    private static let key = "runningPIDs"

    static func record(_ pid: Int32, for id: UUID) {
        var map = UserDefaults.standard.dictionary(forKey: key) as? [String: Int] ?? [:]
        map[id.uuidString] = Int(pid)
        UserDefaults.standard.set(map, forKey: key)
    }

    static func remove(for id: UUID) {
        var map = UserDefaults.standard.dictionary(forKey: key) as? [String: Int] ?? [:]
        map.removeValue(forKey: id.uuidString)
        UserDefaults.standard.set(map, forKey: key)
    }

    /// Termina i processi sshuttle registrati da un'esecuzione precedente.
    static func cleanUpOrphans() {
        let map = UserDefaults.standard.dictionary(forKey: key) as? [String: Int] ?? [:]
        for pid in map.values.map(Int32.init) where isSshuttle(pid) {
            kill(pid, SIGINT)
        }
        UserDefaults.standard.removeObject(forKey: key)
    }

    private static func isSshuttle(_ pid: Int32) -> Bool {
        let result = SshuttleEnvironment.run("/bin/ps", ["-p", String(pid), "-o", "command="], timeout: 5)
        return result.status == 0 && result.output.contains("sshuttle")
    }
}
