import Foundation

/// Come si autentica la connessione SSH di un tunnel.
enum TunnelAuth: String, Codable, CaseIterable, Identifiable {
    /// Chiavi, ssh-agent e ~/.ssh/config (nessuna domanda interattiva).
    case key
    /// Password salvata nel Portachiavi e passata a ssh tramite SSH_ASKPASS.
    case password

    var id: String { rawValue }

    var label: String {
        switch self {
        case .key: return String(localized: "Chiave / agent")
        case .password: return String(localized: "Password")
        }
    }
}

/// Una rete remota raggiungibile tramite sshuttle.
struct TunnelProfile: Codable, Identifiable, Hashable {
    var id = UUID()
    var name = ""
    /// `utente@host[:porta]` oppure un alias di ~/.ssh/config.
    var remote = ""
    /// Reti da instradare nel tunnel, es. `10.0.0.0/8` o `0/0`.
    var subnets: [String] = []
    /// `--auto-nets`: chiede al server le reti da instradare.
    var autoNets = false
    /// `--dns`: inoltra al server anche le richieste DNS.
    var forwardDNS = false
    /// `-x`: reti da escludere dal tunnel.
    var excludes: [String] = []
    var auth: TunnelAuth = .key
    /// Opzioni aggiuntive per ssh, es. `-i ~/.ssh/lavoro -J bastione`.
    var sshOptions = ""
    /// Opzioni aggiuntive per sshuttle, es. `--no-latency-control`.
    var extraArguments = ""
    /// Riconnetti da solo se la connessione cade.
    var autoReconnect = true

    init() {}

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        id = try c.decode(UUID.self, forKey: .id)
        name = try c.decodeIfPresent(String.self, forKey: .name) ?? ""
        remote = try c.decodeIfPresent(String.self, forKey: .remote) ?? ""
        subnets = try c.decodeIfPresent([String].self, forKey: .subnets) ?? []
        autoNets = try c.decodeIfPresent(Bool.self, forKey: .autoNets) ?? false
        forwardDNS = try c.decodeIfPresent(Bool.self, forKey: .forwardDNS) ?? false
        excludes = try c.decodeIfPresent([String].self, forKey: .excludes) ?? []
        auth = try c.decodeIfPresent(TunnelAuth.self, forKey: .auth) ?? .key
        sshOptions = try c.decodeIfPresent(String.self, forKey: .sshOptions) ?? ""
        extraArguments = try c.decodeIfPresent(String.self, forKey: .extraArguments) ?? ""
        autoReconnect = try c.decodeIfPresent(Bool.self, forKey: .autoReconnect) ?? true
    }

    var trimmedRemote: String { remote.trimmingCharacters(in: .whitespacesAndNewlines) }

    var displayName: String {
        let n = name.trimmingCharacters(in: .whitespacesAndNewlines)
        if !n.isEmpty { return n }
        return trimmedRemote.isEmpty ? String(localized: "Nuova connessione") : trimmedRemote
    }

    /// Riassunto delle reti instradate, per l'interfaccia.
    var routesSummary: String {
        var parts = subnets
        if autoNets { parts.append(String(localized: "reti automatiche")) }
        if parts.isEmpty { return String(localized: "nessuna rete") }
        return parts.joined(separator: ", ")
    }

    var passwordAccount: String { "\(id.uuidString).password" }

    /// Motivo per cui il profilo non è utilizzabile, oppure nil se è completo.
    var validationProblem: String? {
        if trimmedRemote.isEmpty { return String(localized: "Indica il server SSH.") }
        if subnets.isEmpty && !autoNets {
            return String(localized: "Indica almeno una rete da instradare oppure attiva le reti automatiche.")
        }
        return nil
    }

    // MARK: - Riga di comando

    /// Argomenti per sshuttle (senza il percorso del programma).
    func sshuttleArguments() -> [String] {
        var args = ["-r", trimmedRemote]
        if autoNets { args.append("--auto-nets") }
        if forwardDNS { args.append("--dns") }
        for exclude in excludes { args += ["-x", exclude] }

        var ssh = ["ssh",
                   "-o", "ServerAliveInterval=15",
                   "-o", "ServerAliveCountMax=3",
                   "-o", "ConnectTimeout=15",
                   "-o", "StrictHostKeyChecking=accept-new"]
        switch auth {
        case .key:
            ssh += ["-o", "BatchMode=yes"]
        case .password:
            ssh += ["-o", "NumberOfPasswordPrompts=1",
                    "-o", "PreferredAuthentications=password,keyboard-interactive"]
        }
        ssh += ShellWords.split(sshOptions).map(ShellWords.expandTilde)
        args += ["-e", ssh.map(ShellWords.quote).joined(separator: " ")]

        args += ShellWords.split(extraArguments).map(ShellWords.expandTilde)
        args += subnets
        return args
    }
}

/// Divisione e quotatura di argomenti in stile shell (per i campi di testo delle opzioni).
enum ShellWords {
    static func split(_ text: String) -> [String] {
        var words: [String] = []
        var current = ""
        var inWord = false
        var quote: Character?
        var escape = false
        for ch in text {
            if escape {
                current.append(ch); escape = false; inWord = true
                continue
            }
            if ch == "\\" && quote != "'" { escape = true; continue }
            if let q = quote {
                if ch == q { quote = nil } else { current.append(ch) }
                continue
            }
            if ch == "'" || ch == "\"" { quote = ch; inWord = true; continue }
            if ch.isWhitespace {
                if inWord { words.append(current); current = ""; inWord = false }
                continue
            }
            current.append(ch); inWord = true
        }
        if inWord { words.append(current) }
        return words
    }

    static func quote(_ word: String) -> String {
        let safe = CharacterSet.alphanumerics.union(CharacterSet(charactersIn: "-_./=:@,+%"))
        if !word.isEmpty && word.unicodeScalars.allSatisfy({ safe.contains($0) }) { return word }
        return "'" + word.replacingOccurrences(of: "'", with: "'\\''") + "'"
    }

    static func expandTilde(_ word: String) -> String {
        word.hasPrefix("~/") ? (word as NSString).expandingTildeInPath : word
    }
}
