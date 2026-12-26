import SwiftUI

/// Pannello che si apre dall'icona nella barra di stato.
struct MenuContentView: View {
    /// Chiude il pannello (prima di aprire una finestra).
    let onAction: () -> Void

    @EnvironmentObject private var manager: TunnelManager
    @EnvironmentObject private var store: ProfileStore

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            header
            Divider()
            banners
            if store.profiles.isEmpty {
                emptyState
            } else {
                ScrollView {
                    VStack(spacing: 2) {
                        ForEach(store.profiles) { profile in
                            TunnelRow(profile: profile, session: manager.session(for: profile.id), onOpen: {
                                onAction()
                                WindowManager.shared.showConnections(select: profile.id)
                            }, onOpenLog: {
                                onAction()
                                WindowManager.shared.showConnections(select: profile.id, log: true)
                            })
                        }
                    }
                    .padding(6)
                }
                .frame(maxHeight: 420)
                .fixedSize(horizontal: false, vertical: true)
            }
            Divider()
            footer
        }
        .frame(width: 360)
    }

    private var header: some View {
        HStack(spacing: 10) {
            Image(nsImage: StatusIcon.image(for: manager.overallState))
                .resizable()
                .frame(width: 30, height: 27)
            VStack(alignment: .leading, spacing: 1) {
                Text("ShuttleBar").font(.headline)
                Text(summary)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            Spacer()
        }
        .padding(12)
    }

    private var summary: String {
        let on = store.profiles.filter { manager.isOn($0.id) }
        let connected = on.filter { manager.session(for: $0.id).state.isConnected }.count
        if on.isEmpty { return String(localized: "Nessun tunnel attivo") }
        if connected == on.count {
            return connected == 1 ? String(localized: "1 tunnel connesso") : String(localized: "\(connected) tunnel connessi")
        }
        return String(localized: "\(connected) di \(on.count) tunnel connessi")
    }

    @ViewBuilder
    private var banners: some View {
        if manager.sshuttlePath == nil {
            Banner(icon: "exclamationmark.triangle.fill", color: .orange,
                   text: String(localized: "sshuttle non è installato. Installalo dal Terminale con: brew install sshuttle"),
                   button: String(localized: "Impostazioni…")) {
                onAction()
                WindowManager.shared.showConnections(general: true)
            }
        } else if manager.privilegeStatus == .missing || manager.privilegeStatus == .outdated {
            Banner(icon: "lock.shield.fill", color: .orange,
                   text: manager.privilegeStatus == .missing
                       ? String(localized: "sshuttle ha bisogno di un permesso di amministratore per gestire il firewall.")
                       : String(localized: "sshuttle è stato aggiornato: il permesso di amministratore va rinnovato."),
                   button: String(localized: "Configura…")) {
                Task { _ = await manager.installPrivileges() }
            }
        }
        if dnsConflict {
            Banner(icon: "info.circle.fill", color: .blue,
                   text: String(localized: "Più tunnel attivi inoltrano il DNS: solo uno può gestirlo davvero."),
                   button: nil, action: {})
        }
    }

    private var dnsConflict: Bool {
        store.profiles.filter { $0.forwardDNS && manager.isOn($0.id) }.count > 1
    }

    private var emptyState: some View {
        VStack(spacing: 10) {
            Image(systemName: "point.3.connected.trianglepath.dotted")
                .font(.system(size: 30))
                .foregroundStyle(.secondary)
            Text("Nessuna connessione configurata")
                .foregroundStyle(.secondary)
            Button("Aggiungi connessione…") {
                onAction()
                WindowManager.shared.showConnections(createNew: true)
            }
        }
        .frame(maxWidth: .infinity)
        .padding(24)
    }

    private var footer: some View {
        HStack {
            Button {
                onAction()
                WindowManager.shared.showConnections()
            } label: {
                Label("Connessioni…", systemImage: "slider.horizontal.3")
            }
            Spacer()
            Button("Disconnetti tutto") { manager.disconnectAll() }
                .disabled(store.desiredActive.isEmpty)
            Menu {
                Button("Impostazioni…") {
                    onAction()
                    WindowManager.shared.showConnections(general: true)
                }
                Button("Informazioni su ShuttleBar") {
                    onAction()
                    WindowManager.shared.showAbout()
                }
                Button("Guida di ShuttleBar") {
                    onAction()
                    NSWorkspace.shared.open(AppInfo.guideURL)
                }
                Button("Comprami un caffè") {
                    onAction()
                    NSWorkspace.shared.open(AppInfo.coffeeURL)
                }
                Divider()
                Button("Esci da ShuttleBar") { NSApp.terminate(nil) }
            } label: {
                Image(systemName: "ellipsis.circle")
            }
            .menuStyle(.borderlessButton)
            .menuIndicator(.hidden)
            .fixedSize()
        }
        .buttonStyle(.borderless)
        .padding(.horizontal, 12)
        .padding(.vertical, 9)
    }
}

/// Riga di un tunnel: stato, nome, dettagli e interruttore.
private struct TunnelRow: View {
    let profile: TunnelProfile
    @ObservedObject var session: TunnelSession
    let onOpen: () -> Void
    let onOpenLog: () -> Void

    @EnvironmentObject private var manager: TunnelManager
    @State private var hovering = false

    /// Il tunnel non è riuscito a connettersi (errore o in attesa di riprovare).
    private var hasProblem: Bool {
        switch session.state {
        case .failed, .retrying: return true
        default: return false
        }
    }

    var body: some View {
        HStack(spacing: 10) {
            StatusDot(state: session.state, isOn: manager.isOn(profile.id))
            VStack(alignment: .leading, spacing: 2) {
                Text(profile.displayName)
                    .fontWeight(.medium)
                    .lineLimit(1)
                StateDescription(profile: profile, state: session.state, isOn: manager.isOn(profile.id))
                    .font(.caption)
                    .lineLimit(2)
            }
            Spacer(minLength: 6)
            if hasProblem {
                Button(action: onOpenLog) {
                    Image(systemName: "doc.text.magnifyingglass")
                }
                .buttonStyle(.borderless)
                .help("Mostra il registro")
            }
            if hovering {
                Button(action: onOpen) {
                    Image(systemName: "info.circle")
                }
                .buttonStyle(.borderless)
                .help("Modifica la connessione")
            }
            Toggle("", isOn: Binding(
                get: { manager.isOn(profile.id) },
                set: { manager.setOn($0, for: profile.id) }
            ))
            .toggleStyle(.switch)
            .labelsHidden()
            .controlSize(.small)
        }
        .padding(.horizontal, 8)
        .padding(.vertical, 7)
        .background(RoundedRectangle(cornerRadius: 7).fill(hovering ? Color.primary.opacity(0.06) : .clear))
        .contentShape(Rectangle())
        .onHover { hovering = $0 }
        .help(profile.trimmedRemote)
    }
}

/// Pallino colorato con lo stato del tunnel.
struct StatusDot: View {
    let state: TunnelSession.State
    let isOn: Bool

    var color: Color {
        switch state {
        case .connected: return .green
        case .starting, .retrying: return .orange
        case .failed: return .red
        case .stopped: return isOn ? .orange : Color.secondary.opacity(0.45)
        }
    }

    var body: some View {
        Circle()
            .fill(
                RadialGradient(colors: [color.opacity(0.75), color], center: .init(x: 0.35, y: 0.3),
                               startRadius: 0, endRadius: 7)
            )
            .overlay(Circle().strokeBorder(.black.opacity(0.18), lineWidth: 0.5))
            .frame(width: 11, height: 11)
            .shadow(color: color.opacity(state.isConnected ? 0.6 : 0), radius: 3)
    }
}

/// Descrizione testuale dello stato.
struct StateDescription: View {
    let profile: TunnelProfile
    let state: TunnelSession.State
    let isOn: Bool

    var body: some View {
        switch state {
        case .stopped:
            Text(profile.routesSummary).foregroundStyle(.secondary)
        case .starting:
            Text("Connessione in corso…").foregroundStyle(.orange)
        case .connected(let since):
            Text("Connesso da \(since, style: .relative) · \(profile.routesSummary)").foregroundStyle(.secondary)
        case .retrying(let at, _, let reason):
            Text("\(reason) Riprovo tra \(at, style: .relative).").foregroundStyle(.orange)
        case .failed(let message):
            Text(message).foregroundStyle(.red)
        }
    }
}

private struct Banner: View {
    let icon: String
    let color: Color
    let text: String
    let button: String?
    let action: () -> Void

    var body: some View {
        HStack(alignment: .top, spacing: 8) {
            Image(systemName: icon).foregroundStyle(color)
            VStack(alignment: .leading, spacing: 6) {
                Text(text).font(.callout).fixedSize(horizontal: false, vertical: true)
                if let button {
                    Button(button, action: action).controlSize(.small)
                }
            }
            Spacer(minLength: 0)
        }
        .padding(10)
        .background(RoundedRectangle(cornerRadius: 8).fill(color.opacity(0.12)))
        .padding(.horizontal, 10)
        .padding(.top, 8)
    }
}
