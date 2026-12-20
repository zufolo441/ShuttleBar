import SwiftUI
import ServiceManagement

/// Impostazioni generali: sshuttle, permessi di amministratore, avvio e notifiche.
struct GeneralSettingsView: View {
    @EnvironmentObject private var manager: TunnelManager

    @State private var launchAtLogin = SMAppService.mainApp.status == .enabled
    @State private var loginItemError: String?
    @State private var privilegeError: String?
    @State private var working = false

    var body: some View {
        Form {
            Section("sshuttle") {
                LabeledContent("Programma") {
                    if let path = manager.sshuttlePath {
                        Text(path).font(.system(.body, design: .monospaced)).textSelection(.enabled)
                    } else {
                        Text("Non trovato").foregroundStyle(.red)
                    }
                }
                TextField("Percorso personalizzato", text: $manager.customSshuttlePath,
                          prompt: Text("automatico (/opt/homebrew/bin, /usr/local/bin)"))
                if manager.sshuttlePath == nil {
                    Text("Installa sshuttle dal Terminale con:  brew install sshuttle")
                        .font(.caption)
                        .textSelection(.enabled)
                        .foregroundStyle(.secondary)
                }
            }

            Section {
                HStack(alignment: .top, spacing: 10) {
                    privilegeIcon
                    VStack(alignment: .leading, spacing: 4) {
                        Text(privilegeTitle).fontWeight(.medium)
                        Text(privilegeDetail)
                            .font(.caption)
                            .foregroundStyle(.secondary)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    Spacer()
                    if manager.isCheckingPrivileges || working {
                        ProgressView().controlSize(.small)
                    }
                }
                HStack {
                    if manager.privilegeStatus != .ready {
                        Button(manager.privilegeStatus == .outdated ? "Rinnova permesso…" : "Configura permesso…") {
                            run { await manager.installPrivileges() }
                        }
                        .disabled(manager.sshuttlePath == nil || working)
                    }
                    if manager.privilegeStatus == .ready || manager.privilegeStatus == .outdated {
                        Button("Rimuovi permesso…") {
                            run { await manager.removePrivileges() }
                        }
                        .disabled(working)
                    }
                    Button("Verifica di nuovo") { manager.refreshEnvironment() }
                        .disabled(working)
                }
                if let privilegeError {
                    Text(privilegeError).font(.caption).foregroundStyle(.red)
                }
            } header: {
                Text("Permessi di amministratore")
            } footer: {
                Text("La regola viene installata in \(SshuttleEnvironment.sudoersFile) e permette di avviare sshuttle come amministratore senza password. Come avverte sshuttle stesso, questo equivale di fatto a concedere al tuo utente i privilegi di amministratore: usala solo su un Mac personale.")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }

            Section("Avvio") {
                Toggle("Apri ShuttleBar al login", isOn: $launchAtLogin)
                    .onChange(of: launchAtLogin) { _ in updateLoginItem() }
                if let loginItemError {
                    Text(loginItemError).font(.caption).foregroundStyle(.red)
                }
                Text("All'avvio ShuttleBar riattiva i tunnel che erano accesi quando è stata chiusa.")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            Section("Notifiche") {
                Toggle("Avvisa quando un tunnel cade, si riconnette o non riesce a connettersi",
                       isOn: $manager.notificationsEnabled)
            }
        }
        .formStyle(.grouped)
        .onAppear { manager.refreshEnvironment() }
    }

    @ViewBuilder
    private var privilegeIcon: some View {
        switch manager.privilegeStatus {
        case .ready:
            Image(systemName: "checkmark.shield.fill").foregroundStyle(.green).font(.title2)
        case .missing, .outdated:
            Image(systemName: "exclamationmark.shield.fill").foregroundStyle(.orange).font(.title2)
        case .unknown:
            Image(systemName: "questionmark.circle").foregroundStyle(.secondary).font(.title2)
        }
    }

    private var privilegeTitle: String {
        switch manager.privilegeStatus {
        case .ready: return String(localized: "Permesso configurato")
        case .missing: return String(localized: "Permesso non configurato")
        case .outdated: return String(localized: "Permesso da rinnovare")
        case .unknown: return String(localized: "Stato sconosciuto")
        }
    }

    private var privilegeDetail: String {
        switch manager.privilegeStatus {
        case .ready:
            return String(localized: "sshuttle può modificare il firewall di macOS senza chiedere la password.")
        case .missing:
            return String(localized: "sshuttle deve modificare il firewall di macOS (pf). Configura il permesso una volta: ti verrà chiesta la password di amministratore.")
        case .outdated:
            return String(localized: "sshuttle è stato aggiornato o spostato: la regola installata non vale più per questa versione.")
        case .unknown:
            return String(localized: "Impossibile verificare il permesso (sshuttle non trovato?).")
        }
    }

    private func run(_ action: @escaping () async -> String?) {
        working = true
        privilegeError = nil
        Task {
            privilegeError = await action()
            working = false
        }
    }

    private func updateLoginItem() {
        loginItemError = nil
        do {
            if launchAtLogin {
                try SMAppService.mainApp.register()
            } else {
                try SMAppService.mainApp.unregister()
            }
        } catch {
            loginItemError = error.localizedDescription
            launchAtLogin = SMAppService.mainApp.status == .enabled
        }
    }
}
