import Foundation
import AppKit

/// Stato del permesso che consente a sshuttle di modificare il firewall senza chiedere la password.
enum PrivilegeStatus: Equatable {
    case unknown
    /// La regola sudoers è installata e vale per la versione attuale di sshuttle.
    case ready
    /// Nessuna regola installata.
    case missing
    /// Una regola c'è, ma per un'altra versione di sshuttle (es. dopo `brew upgrade`).
    case outdated
}

/// Ricerca di sshuttle, verifica e installazione della regola in /etc/sudoers.d.
enum SshuttleEnvironment {
    static let sudoersFile = "/etc/sudoers.d/shuttlebar"
    private static let installedRuleKey = "installedSudoersRule"

    /// PATH usato per sshuttle: le app avviate dal Finder hanno un PATH minimo.
    static let searchPath = ["/opt/homebrew/bin", "/usr/local/bin", "/usr/bin", "/bin", "/usr/sbin", "/sbin"]

    /// Percorso di sshuttle: quello indicato nelle impostazioni, altrimenti il primo trovato.
    static func locate(customPath: String?) -> String? {
        let fm = FileManager.default
        if let custom = customPath?.trimmingCharacters(in: .whitespaces), !custom.isEmpty {
            let expanded = (custom as NSString).expandingTildeInPath
            return fm.isExecutableFile(atPath: expanded) ? expanded : nil
        }
        for dir in searchPath {
            let candidate = dir + "/sshuttle"
            if fm.isExecutableFile(atPath: candidate) { return candidate }
        }
        return nil
    }

    static func processEnvironment() -> [String: String] {
        var env = ProcessInfo.processInfo.environment
        let current = (env["PATH"] ?? "").split(separator: ":").map(String.init)
        env["PATH"] = (searchPath + current.filter { !searchPath.contains($0) }).joined(separator: ":")
        env["LC_ALL"] = "en_US.UTF-8" // messaggi di ssh/sudo in inglese, per riconoscerli
        return env
    }

    /// Esegue un comando e restituisce codice d'uscita e output (stdout + stderr).
    @discardableResult
    static func run(_ executable: String, _ arguments: [String], timeout: TimeInterval = 15) -> (status: Int32, output: String) {
        let process = Process()
        process.executableURL = URL(fileURLWithPath: executable)
        process.arguments = arguments
        process.environment = processEnvironment()
        let pipe = Pipe()
        process.standardOutput = pipe
        process.standardError = pipe
        process.standardInput = FileHandle.nullDevice
        do { try process.run() } catch { return (-1, error.localizedDescription) }
        let deadline = Date().addingTimeInterval(timeout)
        var data = Data()
        let reader = pipe.fileHandleForReading
        while process.isRunning && Date() < deadline {
            data.append(reader.availableData)
        }
        if process.isRunning { process.terminate() }
        data.append(reader.readDataToEndOfFile())
        process.waitUntilExit()
        return (process.terminationStatus, String(decoding: data, as: UTF8.self))
    }

    // MARK: - Regola sudoers

    /// Regola generata da sshuttle per l'utente corrente (`--sudoers-no-modify`).
    static func generatedRule(sshuttle: String) -> String? {
        let result = run(sshuttle, ["--sudoers-no-modify", "--sudoers-user", NSUserName()])
        guard result.status == 0, result.output.contains("Cmnd_Alias") else { return nil }
        // Tieni solo le righe significative (senza i commenti d'avvertimento).
        let lines = result.output.components(separatedBy: .newlines)
            .filter { !$0.hasPrefix("#") && !$0.trimmingCharacters(in: .whitespaces).isEmpty }
        return "# Installato da ShuttleBar: permette a sshuttle di gestire il firewall senza password.\n"
            + lines.joined(separator: "\n") + "\n"
    }

    /// Comando autorizzato dalla regola (la parte dopo `Cmnd_Alias … =`, senza il `*` finale).
    private static func allowedCommand(in rule: String) -> [String]? {
        guard let line = rule.components(separatedBy: .newlines).first(where: { $0.hasPrefix("Cmnd_Alias") }),
              let eq = line.firstIndex(of: "=") else { return nil }
        var words = line[line.index(after: eq)...].split(separator: " ").map(String.init)
        if words.last == "*" { words.removeLast() }
        return words.isEmpty ? nil : words
    }

    static func status(sshuttle: String) -> PrivilegeStatus {
        guard let rule = generatedRule(sshuttle: sshuttle), let command = allowedCommand(in: rule) else {
            return .unknown
        }
        // `sudo -n -l <comando>` non basta: per un amministratore risponde "consentito" a qualunque comando
        // (regola "(ALL) ALL"), anche se poi sudo chiede la password. Si cerca invece nell'elenco delle regole
        // una riga NOPASSWD per esattamente questo comando.
        let listing = run("/usr/bin/sudo", ["-n", "-l"])
        if listing.status == 0, hasPasswordlessRule(for: command, in: listing.output) { return .ready }
        let installedBefore = UserDefaults.standard.string(forKey: installedRuleKey) != nil
        return installedBefore ? .outdated : .missing
    }

    /// Vero se l'output di `sudo -l` contiene una regola NOPASSWD per `command` seguito da qualunque argomento.
    static func hasPasswordlessRule(for command: [String], in listing: String) -> Bool {
        let wanted = (command + ["*"]).joined(separator: " ")
        return listing.components(separatedBy: .newlines).contains { line in
            guard let range = line.range(of: "NOPASSWD:") else { return false }
            // sudo mostra "=" e ":" protetti da "\"; più comandi sulla stessa riga sono separati da ", ".
            let commands = line[range.upperBound...]
                .replacingOccurrences(of: "\\=", with: "=")
                .replacingOccurrences(of: "\\:", with: ":")
                .components(separatedBy: ", ")
            return commands.contains { $0.trimmingCharacters(in: .whitespaces) == wanted }
        }
    }

    enum InstallError: LocalizedError {
        case ruleUnavailable
        case cancelled
        case failed(String)

        var errorDescription: String? {
            switch self {
            case .ruleUnavailable: return String(localized: "sshuttle non ha generato la regola sudoers.")
            case .cancelled: return String(localized: "Operazione annullata.")
            case .failed(let message): return message
            }
        }
    }

    /// Installa (o aggiorna) la regola chiedendo una volta la password di amministratore.
    static func installRule(sshuttle: String) throws {
        guard let rule = generatedRule(sshuttle: sshuttle) else { throw InstallError.ruleUnavailable }
        let temp = FileManager.default.temporaryDirectory.appendingPathComponent("shuttlebar-sudoers-\(UUID().uuidString)")
        try rule.write(to: temp, atomically: true, encoding: .utf8)
        defer { try? FileManager.default.removeItem(at: temp) }

        // Copia come root in un file ignorato da sudo (contiene un punto), verifica, poi attiva.
        let staged = sudoersFile + ".new"
        let script = [
            "/usr/bin/install -m 0440 -o root -g wheel \(ShellWords.quote(temp.path)) \(staged)",
            "/usr/sbin/visudo -cf \(staged)",
            "/bin/mv -f \(staged) \(sudoersFile)",
        ].joined(separator: " && ") + " || { /bin/rm -f \(staged); exit 1; }"
        try runAsAdministrator(script, prompt: String(localized: "ShuttleBar deve permettere a sshuttle di configurare il firewall di macOS."))
        UserDefaults.standard.set(rule, forKey: installedRuleKey)
    }

    static func removeRule() throws {
        try runAsAdministrator("/bin/rm -f \(sudoersFile)",
                               prompt: String(localized: "ShuttleBar deve rimuovere il permesso di sshuttle."))
        UserDefaults.standard.removeObject(forKey: installedRuleKey)
    }

    private static func runAsAdministrator(_ shellScript: String, prompt: String) throws {
        let escaped = shellScript
            .replacingOccurrences(of: "\\", with: "\\\\")
            .replacingOccurrences(of: "\"", with: "\\\"")
        let promptEscaped = prompt.replacingOccurrences(of: "\"", with: "\\\"")
        let source = "do shell script \"\(escaped)\" with prompt \"\(promptEscaped)\" with administrator privileges"
        var error: NSDictionary?
        guard let apple = NSAppleScript(source: source) else { throw InstallError.failed("AppleScript") }
        apple.executeAndReturnError(&error)
        if let error {
            if (error[NSAppleScript.errorNumber] as? Int) == -128 { throw InstallError.cancelled }
            throw InstallError.failed(error[NSAppleScript.errorMessage] as? String ?? String(describing: error))
        }
    }
}
