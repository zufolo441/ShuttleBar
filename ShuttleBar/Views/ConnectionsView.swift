import SwiftUI
import UniformTypeIdentifiers

/// Selezione nella finestra delle connessioni (condivisa, per aprirla su un elemento preciso).
@MainActor
final class ConnectionsNavigation: ObservableObject {
    static let shared = ConnectionsNavigation()

    enum Item: Hashable {
        case profile(UUID)
        case general
    }

    @Published var selection: Item?

    enum DetailTab: Hashable {
        case configuration
        case log
    }

    /// Scheda mostrata nel dettaglio di una connessione.
    @Published var detailTab: DetailTab = .configuration
}

/// Finestra "Connessioni": elenco a sinistra, dettagli a destra.
struct ConnectionsView: View {
    @EnvironmentObject private var store: ProfileStore
    @EnvironmentObject private var manager: TunnelManager
    @ObservedObject private var nav = ConnectionsNavigation.shared

    var body: some View {
        NavigationSplitView {
            sidebarList
            .navigationSplitViewColumnWidth(min: 210, ideal: 240, max: 320)
            .safeAreaInset(edge: .bottom) {
                HStack(spacing: 0) {
                    Button {
                        nav.selection = .profile(store.addNew().id)
                    } label: {
                        Image(systemName: "plus").frame(width: 26, height: 22)
                    }
                    .help("Nuova connessione")
                    Button {
                        if case .profile(let id) = nav.selection { delete(id) }
                    } label: {
                        Image(systemName: "minus").frame(width: 26, height: 22)
                    }
                    .help("Elimina la connessione selezionata")
                    .disabled(selectedProfileID == nil)
                    Spacer()
                }
                .buttonStyle(.borderless)
                .padding(6)
            }
        } detail: {
            switch nav.selection {
            case .profile(let id):
                if let index = store.profiles.firstIndex(where: { $0.id == id }) {
                    ProfileDetailView(profile: $store.profiles[index], session: manager.session(for: id))
                        .id(id)
                } else {
                    placeholder
                }
            case .general:
                ScrollView { GeneralSettingsView().padding(.vertical, 8) }
            case nil:
                placeholder
            }
        }
        .frame(minWidth: 760, minHeight: 500)
    }

    /// Elenco a sinistra. Su macOS 13–14 la List con stile barra laterale, in questa finestra creata a mano,
    /// può misurare male i testi (tutto troncato alla prima lettera, anche allargando la colonna): lì si usa
    /// una barra laterale disegnata senza List.
    @ViewBuilder
    private var sidebarList: some View {
        if #available(macOS 15, *) {
            List(selection: $nav.selection) {
                Section("Connessioni") {
                    ForEach(store.profiles) { profile in
                        SidebarRow(profile: profile, session: manager.session(for: profile.id))
                            .tag(ConnectionsNavigation.Item.profile(profile.id))
                            .contextMenu { profileMenu(profile.id) }
                    }
                    .onMove { store.move(fromOffsets: $0, toOffset: $1) }
                }
                Section {
                    Label("Impostazioni generali", systemImage: "gearshape")
                        .tag(ConnectionsNavigation.Item.general)
                }
            }
            .listStyle(.sidebar)
        } else {
            PlainSidebar(menu: { AnyView(profileMenu($0)) })
        }
    }

    @ViewBuilder
    private func profileMenu(_ id: UUID) -> some View {
        Button("Duplica") {
            if let copy = store.duplicate(id: id) { nav.selection = .profile(copy.id) }
        }
        Divider()
        Button("Elimina", role: .destructive) { delete(id) }
    }

    private var selectedProfileID: UUID? {
        if case .profile(let id) = nav.selection { return id }
        return nil
    }

    private var placeholder: some View {
        VStack(spacing: 10) {
            Image(systemName: "point.3.connected.trianglepath.dotted")
                .font(.system(size: 40, weight: .light))
                .foregroundStyle(.secondary)
            Text("Seleziona o crea una connessione")
                .foregroundStyle(.secondary)
            Button("Nuova connessione") { nav.selection = .profile(store.addNew().id) }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    private func delete(_ id: UUID) {
        let index = store.profiles.firstIndex { $0.id == id } ?? 0
        manager.deleteProfile(id)
        if store.profiles.isEmpty {
            nav.selection = .general
        } else {
            nav.selection = .profile(store.profiles[min(index, store.profiles.count - 1)].id)
        }
    }
}

/// Barra laterale senza List (macOS 13–14): stesse righe, selezione e riordino col trascinamento.
private struct PlainSidebar: View {
    let menu: (UUID) -> AnyView

    @EnvironmentObject private var store: ProfileStore
    @EnvironmentObject private var manager: TunnelManager
    @ObservedObject private var nav = ConnectionsNavigation.shared
    @State private var dragging: UUID?

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 2) {
                Text("Connessioni")
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(.secondary)
                    .padding(.horizontal, 8)
                    .padding(.bottom, 2)
                ForEach(store.profiles) { profile in
                    item(.profile(profile.id)) {
                        SidebarRow(profile: profile, session: manager.session(for: profile.id))
                    }
                    .contextMenu { menu(profile.id) }
                    .onDrag {
                        dragging = profile.id
                        return NSItemProvider(object: profile.id.uuidString as NSString)
                    }
                    .onDrop(of: [.text], delegate: ReorderDropDelegate(target: profile.id, store: store,
                                                                       dragging: $dragging))
                }
                item(.general) {
                    Label {
                        Text("Impostazioni generali")
                    } icon: {
                        Image(systemName: "gearshape").foregroundStyle(Color.accentColor)
                    }
                }
                .padding(.top, 12)
            }
            .padding(.horizontal, 10)
            .padding(.vertical, 10)
        }
    }

    private func item<Content: View>(_ tag: ConnectionsNavigation.Item,
                                      @ViewBuilder content: () -> Content) -> some View {
        content()
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, 8)
            .padding(.vertical, 5)
            .background(RoundedRectangle(cornerRadius: 6)
                .fill(nav.selection == tag ? Color.accentColor.opacity(0.22) : Color.clear))
            .contentShape(Rectangle())
            .onTapGesture { nav.selection = tag }
    }
}

/// Riordino delle connessioni trascinandole nella barra laterale senza List.
private struct ReorderDropDelegate: DropDelegate {
    let target: UUID
    let store: ProfileStore
    @Binding var dragging: UUID?

    func dropEntered(info: DropInfo) {
        guard let dragging, dragging != target,
              let from = store.profiles.firstIndex(where: { $0.id == dragging }),
              let to = store.profiles.firstIndex(where: { $0.id == target }) else { return }
        withAnimation { store.move(fromOffsets: IndexSet(integer: from), toOffset: to > from ? to + 1 : to) }
    }

    func dropUpdated(info: DropInfo) -> DropProposal? { DropProposal(operation: .move) }

    func performDrop(info: DropInfo) -> Bool {
        dragging = nil
        return true
    }
}

private struct SidebarRow: View {
    let profile: TunnelProfile
    @ObservedObject var session: TunnelSession
    @EnvironmentObject private var manager: TunnelManager

    var body: some View {
        HStack(spacing: 8) {
            StatusDot(state: session.state, isOn: manager.isOn(profile.id))
            VStack(alignment: .leading, spacing: 1) {
                Text(profile.displayName).lineLimit(1)
                Text(profile.trimmedRemote.isEmpty ? "—" : profile.trimmedRemote)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
            }
        }
        .padding(.vertical, 2)
    }
}

// MARK: - Dettaglio di una connessione

private struct ProfileDetailView: View {
    @Binding var profile: TunnelProfile
    @ObservedObject var session: TunnelSession

    @EnvironmentObject private var manager: TunnelManager
    @ObservedObject private var nav = ConnectionsNavigation.shared

    var body: some View {
        VStack(spacing: 0) {
            statusHeader
            Divider()
            Picker("", selection: $nav.detailTab) {
                Text("Configurazione").tag(ConnectionsNavigation.DetailTab.configuration)
                Text("Registro").tag(ConnectionsNavigation.DetailTab.log)
            }
            .pickerStyle(.segmented)
            .labelsHidden()
            .frame(width: 280)
            .padding(.vertical, 10)

            if nav.detailTab == .configuration {
                ProfileEditor(profile: $profile)
            } else {
                LogView(session: session)
            }
        }
    }

    private var isOn: Bool { manager.isOn(profile.id) }

    /// Il tunnel è attivo con una configurazione diversa da quella mostrata.
    private var needsRestart: Bool {
        guard let running = session.runningProfile else { return false }
        return running != profile
    }

    private var statusHeader: some View {
        HStack(spacing: 12) {
            StatusDot(state: session.state, isOn: isOn)
                .scaleEffect(1.4)
            VStack(alignment: .leading, spacing: 2) {
                Text(profile.displayName).font(.title3.weight(.semibold))
                StateDescription(profile: profile, state: session.state, isOn: isOn)
                    .font(.callout)
                    .lineLimit(2)
            }
            Spacer()
            if needsRestart {
                Button("Applica e riconnetti") { manager.restartIfRunning(profile.id) }
            }
            if case .failed = session.state, isOn {
                Button("Riprova") { manager.setOn(true, for: profile.id) }
            }
            Toggle("Attivo", isOn: Binding(
                get: { isOn },
                set: { manager.setOn($0, for: profile.id) }
            ))
            .toggleStyle(.switch)
            .disabled(profile.validationProblem != nil && !isOn)
        }
        .padding(16)
    }
}

private struct ProfileEditor: View {
    @Binding var profile: TunnelProfile

    @State private var subnetsText = ""
    @State private var excludesText = ""
    @State private var password = ""
    @State private var loaded = false

    private let sshHosts = ProfileStore.sshConfigHosts()

    var body: some View {
        Form {
            Section("Connessione") {
                TextField("Nome", text: $profile.name, prompt: Text("es. Ufficio"))
                HStack {
                    TextField("Server SSH", text: $profile.remote, prompt: Text("utente@server.it oppure alias di ~/.ssh/config"))
                    if !sshHosts.isEmpty {
                        Menu {
                            ForEach(sshHosts, id: \.self) { host in
                                Button(host) { profile.remote = host }
                            }
                        } label: {
                            Image(systemName: "list.bullet")
                        }
                        .menuStyle(.borderlessButton)
                        .fixedSize()
                        .help("Scegli un host da ~/.ssh/config")
                    }
                }
                if let problem = profile.validationProblem {
                    Label(problem, systemImage: "exclamationmark.triangle")
                        .font(.caption)
                        .foregroundStyle(.orange)
                }
            }

            Section {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Reti da instradare nel tunnel (una per riga)")
                    TextEditor(text: $subnetsText)
                        .font(.system(.body, design: .monospaced))
                        .frame(minHeight: 70)
                        .scrollContentBackground(.hidden)
                        .padding(4)
                        .background(RoundedRectangle(cornerRadius: 6).fill(Color(nsColor: .textBackgroundColor)))
                    Text("Esempi: 10.0.0.0/8, 192.168.10.0/24. Con 0/0 passa nel tunnel tutto il traffico.")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                Toggle("Rileva automaticamente le reti del server (--auto-nets)", isOn: $profile.autoNets)
                Toggle("Inoltra anche il DNS (--dns)", isOn: $profile.forwardDNS)
                VStack(alignment: .leading, spacing: 4) {
                    Text("Reti da escludere (una per riga, facoltativo)")
                    TextEditor(text: $excludesText)
                        .font(.system(.body, design: .monospaced))
                        .frame(minHeight: 44)
                        .scrollContentBackground(.hidden)
                        .padding(4)
                        .background(RoundedRectangle(cornerRadius: 6).fill(Color(nsColor: .textBackgroundColor)))
                }
            } header: {
                Text("Reti")
            }

            Section("Autenticazione") {
                Picker("Metodo", selection: $profile.auth) {
                    ForEach(TunnelAuth.allCases) { Text($0.label).tag($0) }
                }
                .pickerStyle(.segmented)
                if profile.auth == .password {
                    SecureField("Password", text: $password, prompt: Text("Salvata nel Portachiavi"))
                    Text("La password viene passata a ssh senza mai comparire sulla riga di comando.")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                } else {
                    Text("Usa le chiavi in ~/.ssh, ssh-agent e le impostazioni di ~/.ssh/config (anche ProxyJump). Nessuna domanda interattiva: se serve una password la connessione fallisce con un messaggio chiaro.")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }

            Section("Avanzate") {
                TextField("Opzioni ssh", text: $profile.sshOptions, prompt: Text("es. -i ~/.ssh/lavoro -J bastione"))
                TextField("Opzioni sshuttle", text: $profile.extraArguments, prompt: Text("es. --no-latency-control"))
                Toggle("Riconnetti automaticamente se la connessione cade", isOn: $profile.autoReconnect)
                LabeledContent("Comando") {
                    Text("sshuttle " + profile.sshuttleArguments().map(ShellWords.quote).joined(separator: " "))
                        .font(.system(.caption, design: .monospaced))
                        .textSelection(.enabled)
                        .multilineTextAlignment(.leading)
                }
            }
        }
        .formStyle(.grouped)
        .onAppear {
            subnetsText = profile.subnets.joined(separator: "\n")
            excludesText = profile.excludes.joined(separator: "\n")
            password = Keychain.get(profile.passwordAccount) ?? ""
            DispatchQueue.main.async { loaded = true }
        }
        .onChange(of: subnetsText) { _ in
            guard loaded else { return }
            profile.subnets = Self.lines(subnetsText)
        }
        .onChange(of: excludesText) { _ in
            guard loaded else { return }
            profile.excludes = Self.lines(excludesText)
        }
        .onChange(of: password) { _ in
            guard loaded else { return }
            Keychain.set(password, for: profile.passwordAccount)
        }
    }

    /// Righe non vuote, accettando anche virgole e spazi come separatori.
    static func lines(_ text: String) -> [String] {
        text.components(separatedBy: CharacterSet(charactersIn: "\n,; \t"))
            .map { $0.trimmingCharacters(in: .whitespaces) }
            .filter { !$0.isEmpty }
    }
}

// MARK: - Registro

private struct LogView: View {
    @ObservedObject var session: TunnelSession

    var body: some View {
        VStack(spacing: 0) {
            ScrollViewReader { proxy in
                ScrollView {
                    LazyVStack(alignment: .leading, spacing: 1) {
                        ForEach(Array(session.log.enumerated()), id: \.offset) { index, line in
                            Text(line)
                                .font(.system(.caption, design: .monospaced))
                                .foregroundStyle(color(for: line))
                                .textSelection(.enabled)
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .id(index)
                        }
                    }
                    .padding(10)
                }
                .background(Color(nsColor: .textBackgroundColor))
                .onChange(of: session.log.count) { _ in
                    if let last = session.log.indices.last { proxy.scrollTo(last, anchor: .bottom) }
                }
                .onAppear {
                    if let last = session.log.indices.last { proxy.scrollTo(last, anchor: .bottom) }
                }
            }
            .overlay {
                if session.log.isEmpty {
                    Text("Il registro è vuoto: comparirà qui l'output di sshuttle.")
                        .foregroundStyle(.secondary)
                }
            }
            Divider()
            HStack {
                Button("Copia registro") {
                    NSPasteboard.general.clearContents()
                    NSPasteboard.general.setString(session.log.joined(separator: "\n"), forType: .string)
                }
                Button("Svuota") { session.clearLog() }
                Spacer()
            }
            .padding(10)
        }
    }

    private func color(for line: String) -> Color {
        let l = line.lowercased()
        if l.contains("connected to server") { return .green }
        if l.contains("error") || l.contains("fatal") || l.contains("denied") || l.contains("failed") { return .red }
        if line.contains("$ sshuttle") || line.contains("] — ") { return .secondary }
        return .primary
    }
}
