import Foundation
import AppKit
import Network
import UserNotifications

/// Coordina tutti i tunnel: accensione e spegnimento, ripristino all'avvio,
/// riconnessione quando torna la rete, notifiche e stato complessivo per l'icona.
@MainActor
final class TunnelManager: ObservableObject {
    static let shared = TunnelManager()

    let store = ProfileStore.shared

    @Published private(set) var overallState: StatusIconState = .idle
    @Published private(set) var sshuttlePath: String?
    @Published private(set) var privilegeStatus: PrivilegeStatus = .unknown
    @Published private(set) var isCheckingPrivileges = false
    /// Incrementato a ogni cambio di stato di un tunnel, per aggiornare le viste riassuntive.
    @Published private(set) var revision = 0

    @Published var customSshuttlePath: String {
        didSet {
            UserDefaults.standard.set(customSshuttlePath, forKey: "customSshuttlePath")
            refreshEnvironment()
        }
    }
    @Published var notificationsEnabled: Bool {
        didSet {
            UserDefaults.standard.set(notificationsEnabled, forKey: "notificationsEnabled")
            if notificationsEnabled { requestNotificationPermission() }
        }
    }

    private var sessions: [UUID: TunnelSession] = [:]
    private let pathMonitor = NWPathMonitor()
    private var networkAvailable = true
    private var didRestore = false

    private init() {
        customSshuttlePath = UserDefaults.standard.string(forKey: "customSshuttlePath") ?? ""
        notificationsEnabled = UserDefaults.standard.object(forKey: "notificationsEnabled") as? Bool ?? true
        sshuttlePath = SshuttleEnvironment.locate(customPath: customSshuttlePath)

        pathMonitor.pathUpdateHandler = { [weak self] path in
            let available = path.status == .satisfied
            Task { @MainActor in self?.networkChanged(available: available) }
        }
        pathMonitor.start(queue: DispatchQueue(label: "ShuttleBar.network"))

        // Al risveglio il collegamento è quasi sempre caduto: riprova appena la rete è pronta.
        NSWorkspace.shared.notificationCenter.addObserver(
            forName: NSWorkspace.didWakeNotification, object: nil, queue: .main
        ) { [weak self] _ in
            Task { @MainActor in self?.didWake() }
        }
    }

    // MARK: - Sessioni

    func session(for id: UUID) -> TunnelSession {
        if let existing = sessions[id] { return existing }
        let session = TunnelSession(id: id)
        session.onStateChange = { [weak self] session, old, new in
            self?.sessionChanged(session, from: old, to: new)
        }
        session.isNetworkAvailable = { [weak self] in self?.networkAvailable ?? true }
        sessions[id] = session
        return session
    }

    /// Vero se l'utente ha acceso questo tunnel (anche se è in riconnessione o in errore).
    func isOn(_ id: UUID) -> Bool {
        store.desiredActive.contains(id)
    }

    func setOn(_ on: Bool, for id: UUID) {
        session(for: id).openLogOnFailure = on
        store.setDesired(on, for: id)
        if on { start(id) } else { session(for: id).stop() }
    }

    private func start(_ id: UUID) {
        guard let profile = store.profile(id: id) else { return }
        let session = session(for: id)
        if let problem = profile.validationProblem {
            session.stopAndFail(problem)
            return
        }
        guard let path = sshuttlePath else {
            session.stopAndFail(String(localized: "sshuttle non trovato. Installalo con: brew install sshuttle"))
            return
        }
        session.start(profile: profile, sshuttlePath: path)
    }

    /// Riavvia un tunnel acceso dopo una modifica al profilo.
    func restartIfRunning(_ id: UUID) {
        guard isOn(id) else { return }
        let session = session(for: id)
        session.openLogOnFailure = true
        if session.state.isActive {
            session.stop()
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) { [weak self] in
                guard let self, self.isOn(id) else { return }
                self.start(id)
            }
        } else {
            start(id)
        }
    }

    func deleteProfile(_ id: UUID) {
        if let session = sessions[id] {
            session.stop()
            sessions.removeValue(forKey: id)
        }
        store.delete(id: id)
        recomputeOverallState()
    }

    func disconnectAll() {
        for id in store.desiredActive { setOn(false, for: id) }
    }

    var activeCount: Int {
        store.profiles.filter { session(for: $0.id).state.isConnected }.count
    }

    // MARK: - Avvio e chiusura dell'app

    /// Ripristina i tunnel lasciati accesi alla chiusura precedente.
    func restoreOnLaunch() {
        guard !didRestore else { return }
        didRestore = true
        PIDRegistry.cleanUpOrphans()
        if notificationsEnabled { requestNotificationPermission() }
        refreshEnvironment()
        // Breve attesa: i processi orfani hanno il tempo di ripristinare il firewall.
        DispatchQueue.main.asyncAfter(deadline: .now() + 1) { [weak self] in
            guard let self else { return }
            for profile in self.store.profiles where self.isOn(profile.id) {
                self.start(profile.id)
            }
        }
    }

    /// Ferma tutti i tunnel senza dimenticare quali erano accesi (verranno ripristinati).
    func stopAllForQuit() {
        for session in sessions.values {
            session.terminateAndWait(timeout: 3)
        }
    }

    var hasRunningProcesses: Bool {
        sessions.values.contains { $0.pid != nil }
    }

    // MARK: - Ambiente e permessi

    func refreshEnvironment() {
        sshuttlePath = SshuttleEnvironment.locate(customPath: customSshuttlePath)
        guard let path = sshuttlePath else {
            privilegeStatus = .unknown
            return
        }
        isCheckingPrivileges = true
        Task.detached(priority: .userInitiated) {
            let status = SshuttleEnvironment.status(sshuttle: path)
            await MainActor.run {
                self.privilegeStatus = status
                self.isCheckingPrivileges = false
            }
        }
    }

    /// Installa la regola sudoers; restituisce un messaggio d'errore oppure nil.
    func installPrivileges() async -> String? {
        guard let path = sshuttlePath else { return String(localized: "sshuttle non trovato.") }
        let result: String? = await Task.detached(priority: .userInitiated) {
            do {
                try SshuttleEnvironment.installRule(sshuttle: path)
                return nil
            } catch SshuttleEnvironment.InstallError.cancelled {
                return ""
            } catch {
                return error.localizedDescription
            }
        }.value
        refreshEnvironment()
        if result == nil {
            // Riprova i tunnel fermi per mancanza di permessi.
            for profile in store.profiles where isOn(profile.id) {
                if case .permissions = session(for: profile.id).lastFailure { start(profile.id) }
            }
        }
        return result?.isEmpty == true ? nil : result
    }

    func removePrivileges() async -> String? {
        let result: String? = await Task.detached(priority: .userInitiated) {
            do { try SshuttleEnvironment.removeRule(); return nil }
            catch SshuttleEnvironment.InstallError.cancelled { return nil }
            catch { return error.localizedDescription }
        }.value
        refreshEnvironment()
        return result
    }

    // MARK: - Rete

    private func networkChanged(available: Bool) {
        let cameBack = available && !networkAvailable
        networkAvailable = available
        guard cameBack else { return }
        // Attendi che la nuova rete sia stabile, poi riprova subito i tunnel in attesa.
        DispatchQueue.main.asyncAfter(deadline: .now() + 2) { [weak self] in
            guard let self else { return }
            for session in self.sessions.values { session.retryNowIfWaiting() }
        }
    }

    private func didWake() {
        DispatchQueue.main.asyncAfter(deadline: .now() + 5) { [weak self] in
            guard let self, self.networkAvailable else { return }
            for session in self.sessions.values { session.retryNowIfWaiting() }
        }
    }

    // MARK: - Stato complessivo e notifiche

    private func sessionChanged(_ session: TunnelSession, from old: TunnelSession.State, to new: TunnelSession.State) {
        revision += 1
        recomputeOverallState()
        switch new {
        case .failed, .retrying:
            // Il tentativo chiesto dall'utente non è riuscito: mostra subito il perché.
            if session.openLogOnFailure {
                session.openLogOnFailure = false
                WindowManager.shared.showConnections(select: session.id, log: true)
            }
        case .connected, .stopped:
            session.openLogOnFailure = false
        case .starting:
            break
        }
        guard notificationsEnabled, let profile = store.profile(id: session.id) else { return }
        switch (old, new) {
        case (.connected, .retrying(_, _, let reason)):
            notify(String(localized: "Connessione persa: \(profile.displayName)"),
                   String(localized: "\(reason) Nuovo tentativo a breve."), profile: profile.id)
        case (_, .connected):
            if case .retrying = old {
                notify(String(localized: "Riconnesso: \(profile.displayName)"), profile.routesSummary, profile: profile.id)
            }
        case (_, .failed(let message)):
            notify(String(localized: "Impossibile connettere \(profile.displayName)"), message, profile: profile.id)
        default:
            break
        }
    }

    private func recomputeOverallState() {
        let wanted = store.profiles.filter { isOn($0.id) }
        if wanted.isEmpty {
            overallState = .idle
            return
        }
        let states = wanted.map { session(for: $0.id).state }
        if states.contains(where: { if case .failed = $0 { return true } else { return false } }) {
            overallState = .error
        } else if states.allSatisfy({ $0.isConnected }) {
            overallState = .connected
        } else {
            overallState = .connecting
        }
    }

    private func requestNotificationPermission() {
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound]) { _, _ in }
    }

    private func notify(_ title: String, _ body: String, profile: UUID) {
        let content = UNMutableNotificationContent()
        content.title = title
        content.body = body
        content.userInfo = [NotificationHandler.profileKey: profile.uuidString]
        let request = UNNotificationRequest(identifier: UUID().uuidString, content: content, trigger: nil)
        UNUserNotificationCenter.current().add(request)
    }
}

extension TunnelSession.State {
    var isConnected: Bool {
        if case .connected = self { return true }
        return false
    }
}

extension TunnelSession {
    /// Segna il tunnel come in errore senza avviare nulla (profilo incompleto, sshuttle mancante…).
    func stopAndFail(_ message: String) {
        stop()
        markFailed(message)
    }
}
