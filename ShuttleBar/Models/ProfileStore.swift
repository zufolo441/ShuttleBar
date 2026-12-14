import Foundation

/// Connessioni salvate e insieme dei tunnel che l'utente vuole attivi.
/// L'insieme dei tunnel attivi sopravvive alla chiusura dell'app: all'avvio vengono ripristinati.
@MainActor
final class ProfileStore: ObservableObject {
    static let shared = ProfileStore()

    @Published var profiles: [TunnelProfile] = [] {
        didSet { saveProfiles() }
    }

    /// Tunnel che l'utente ha acceso (e che restano da riaccendere al prossimo avvio).
    @Published private(set) var desiredActive: Set<UUID> = [] {
        didSet { saveDesired() }
    }

    private let profilesKey = "profiles.v1"
    private let desiredKey = "activeTunnels.v1"
    private let defaults = UserDefaults.standard

    private init() {
        if let data = defaults.data(forKey: profilesKey),
           let decoded = try? JSONDecoder().decode([TunnelProfile].self, from: data) {
            profiles = decoded
        }
        if let ids = defaults.stringArray(forKey: desiredKey) {
            desiredActive = Set(ids.compactMap(UUID.init(uuidString:)))
                .intersection(profiles.map(\.id))
        }
    }

    private func saveProfiles() {
        if let data = try? JSONEncoder().encode(profiles) {
            defaults.set(data, forKey: profilesKey)
        }
    }

    private func saveDesired() {
        defaults.set(desiredActive.map(\.uuidString).sorted(), forKey: desiredKey)
    }

    func profile(id: UUID) -> TunnelProfile? {
        profiles.first { $0.id == id }
    }

    func setDesired(_ on: Bool, for id: UUID) {
        if on { desiredActive.insert(id) } else { desiredActive.remove(id) }
    }

    @discardableResult
    func addNew() -> TunnelProfile {
        var p = TunnelProfile()
        p.subnets = []
        profiles.append(p)
        return p
    }

    func duplicate(id: UUID) -> TunnelProfile? {
        guard let original = profile(id: id) else { return nil }
        var copy = original
        copy.id = UUID()
        copy.name = String(localized: "\(original.displayName) (copia)")
        profiles.append(copy)
        if let pwd = Keychain.get(original.passwordAccount) {
            Keychain.set(pwd, for: copy.passwordAccount)
        }
        return copy
    }

    func delete(id: UUID) {
        guard let p = profile(id: id) else { return }
        Keychain.delete(p.passwordAccount)
        desiredActive.remove(id)
        profiles.removeAll { $0.id == id }
    }

    /// Elimina le connessioni create e lasciate vuote.
    func removeIncompleteNewProfiles() {
        for p in profiles where p.trimmedRemote.isEmpty && p.name.trimmingCharacters(in: .whitespaces).isEmpty {
            delete(id: p.id)
        }
    }

    func move(fromOffsets: IndexSet, toOffset: Int) {
        profiles.move(fromOffsets: fromOffsets, toOffset: toOffset)
    }

    /// Alias definiti in ~/.ssh/config (senza caratteri jolly), da proporre come server.
    static func sshConfigHosts() -> [String] {
        let url = FileManager.default.homeDirectoryForCurrentUser.appendingPathComponent(".ssh/config")
        guard let text = try? String(contentsOf: url, encoding: .utf8) else { return [] }
        var hosts: [String] = []
        for raw in text.components(separatedBy: .newlines) {
            let line = raw.trimmingCharacters(in: .whitespaces)
            let parts = line.split(maxSplits: 1, whereSeparator: { $0 == " " || $0 == "\t" || $0 == "=" })
            guard parts.count == 2, parts[0].lowercased() == "host" else { continue }
            for alias in parts[1].split(separator: " ") where !alias.contains("*") && !alias.contains("?") && !alias.hasPrefix("!") {
                hosts.append(String(alias))
            }
        }
        return hosts
    }
}
