import Foundation

/// Quando ssh ha bisogno della password, avvia l'eseguibile di ShuttleBar come `SSH_ASKPASS`.
/// In quel caso l'app non mostra interfaccia: stampa la password del profilo indicato
/// (letta dal Portachiavi) ed esce subito.
enum AskPass {
    static let environmentKey = "SHUTTLEBAR_ASKPASS_PROFILE"

    /// Da chiamare all'avvio, prima di qualsiasi interfaccia.
    static func handleIfNeeded() {
        guard let profileID = ProcessInfo.processInfo.environment[environmentKey] else { return }
        let prompt = CommandLine.arguments.dropFirst().joined(separator: " ").lowercased()
        // Rispondi solo alle richieste di password: a domande di conferma rispondi "no".
        guard prompt.contains("password") || prompt.contains("passphrase") || prompt.isEmpty,
              let password = Keychain.get("\(profileID).password")
        else {
            exit(1)
        }
        FileHandle.standardOutput.write(Data((password + "\n").utf8))
        exit(0)
    }
}
