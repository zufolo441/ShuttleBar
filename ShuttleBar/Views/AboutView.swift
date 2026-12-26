import SwiftUI

/// Dati mostrati nella finestra "Informazioni su ShuttleBar".
enum AppInfo {
    static let author = "Francesco Consumi"
    static let licenseName = "MIT"
    /// Guida utente online (sorgenti in docs/), nella lingua dell'interfaccia.
    /// Pagina "Buy Me a Coffee" dell'autore.
    static let coffeeURL = URL(string: "https://buymeacoffee.com/zufolo441")!

    static var guideURL: URL {
        let italian = Bundle.main.preferredLocalizations.first?.hasPrefix("it") ?? false
        return URL(string: "https://zufolo441.github.io/ShuttleBar/\(italian ? "it/" : "")docs/")!
    }

    private static func infoValue(_ key: String) -> String {
        Bundle.main.object(forInfoDictionaryKey: key) as? String ?? ""
    }

    static var name: String {
        let display = infoValue("CFBundleDisplayName")
        return display.isEmpty ? infoValue("CFBundleName") : display
    }
    static var version: String { infoValue("CFBundleShortVersionString") }
    static var build: String { infoValue("CFBundleVersion") }
    static var copyright: String { infoValue("NSHumanReadableCopyright") }
}

struct AboutView: View {
    var body: some View {
        VStack(spacing: 0) {
            Image(nsImage: NSApp.applicationIconImage)
                .resizable()
                .interpolation(.high)
                .frame(width: 112, height: 112)
                .padding(.top, 24)

            Text(AppInfo.name)
                .font(.title.weight(.semibold))
                .padding(.top, 10)

            Text("Versione \(AppInfo.version) (\(AppInfo.build))")
                .font(.callout)
                .foregroundStyle(.secondary)
                .textSelection(.enabled)
                .padding(.top, 2)

            Text("Collega il Mac a una o più reti remote tramite sshuttle,\ndirettamente dalla barra di stato.")
                .font(.callout)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, 14)
                .padding(.horizontal, 24)

            Grid(alignment: .leading, horizontalSpacing: 8, verticalSpacing: 6) {
                GridRow {
                    Text("Autore:").foregroundStyle(.secondary).gridColumnAlignment(.trailing)
                    Text(AppInfo.author)
                }
                GridRow {
                    Text("Licenza:").foregroundStyle(.secondary)
                    Text(AppInfo.licenseName)
                }
                GridRow {
                    Text("Basato su:").foregroundStyle(.secondary)
                    Link("sshuttle", destination: URL(string: "https://github.com/sshuttle/sshuttle")!)
                }
                GridRow {
                    Text("Guida:").foregroundStyle(.secondary)
                    Link("Guida utente di ShuttleBar", destination: AppInfo.guideURL)
                }
            }
            .font(.callout)
            .padding(.top, 16)

            if !AppInfo.copyright.isEmpty {
                Text(AppInfo.copyright)
                    .font(.caption)
                    .foregroundStyle(.tertiary)
                    .padding(.top, 16)
            }
            Spacer(minLength: 20)
        }
        .frame(width: 380)
    }
}
