import SwiftUI
import AppKit
import Combine
import UserNotifications

@main
struct ShuttleBarApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) private var appDelegate

    init() {
        // Se avviata da ssh come SSH_ASKPASS, risponde con la password ed esce.
        AskPass.handleIfNeeded()
    }

    var body: some Scene {
        // L'interfaccia vive nella barra di stato (vedi AppDelegate); ⌘, apre le impostazioni.
        Settings {
            GeneralSettingsView()
                .environmentObject(TunnelManager.shared)
                .frame(width: 520)
                .padding(.vertical, 8)
        }
        .commands {
            // Menu ShuttleBar (visibile mentre è aperta una finestra): apre la nostra finestra Informazioni.
            CommandGroup(replacing: .appInfo) {
                Button("Informazioni su ShuttleBar") { WindowManager.shared.showAbout() }
            }
            CommandGroup(after: .appSettings) {
                Button("Connessioni…") { WindowManager.shared.showConnections() }
                    .keyboardShortcut("k", modifiers: [.command, .shift])
            }
            CommandGroup(replacing: .help) {
                Button("Guida di ShuttleBar") { NSWorkspace.shared.open(AppInfo.guideURL) }
                    .keyboardShortcut("?", modifiers: .command)
                Divider()
                Button("Comprami un caffè") { NSWorkspace.shared.open(AppInfo.coffeeURL) }
            }
        }
    }
}

/// Icona nella barra di stato, pannello delle connessioni e ciclo di vita dei tunnel.
@MainActor
final class AppDelegate: NSObject, NSApplicationDelegate {
    private var statusItem: NSStatusItem?
    private let popover = NSPopover()
    private var cancellables = Set<AnyCancellable>()
    private let manager = TunnelManager.shared

    func applicationDidFinishLaunching(_ notification: Notification) {
        NSApp.setActivationPolicy(.accessory)

        // Un clic su una notifica di errore apre il registro della connessione.
        UNUserNotificationCenter.current().delegate = NotificationHandler.shared

        let item = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
        item.button?.image = StatusIcon.image(for: .idle)
        item.button?.imagePosition = .imageOnly
        item.button?.target = self
        item.button?.action = #selector(togglePopover(_:))
        statusItem = item

        let hosting = NSHostingController(rootView: MenuContentView(onAction: { [weak self] in self?.closePopover() })
            .environmentObject(manager)
            .environmentObject(ProfileStore.shared))
        hosting.sizingOptions = .preferredContentSize
        popover.contentViewController = hosting
        popover.behavior = .transient
        popover.animates = true

        manager.$overallState
            .receive(on: RunLoop.main)
            .sink { [weak self] state in self?.updateStatusItem(state) }
            .store(in: &cancellables)

        ProfileStore.shared.removeIncompleteNewProfiles()
        manager.restoreOnLaunch()

        // Primo avvio: nessuna connessione, apri subito il gestore.
        if ProfileStore.shared.profiles.isEmpty {
            WindowManager.shared.showConnections(createNew: true)
        }
    }

    private func updateStatusItem(_ state: StatusIconState) {
        statusItem?.button?.image = StatusIcon.image(for: state)
        let tip: String
        switch state {
        case .idle: tip = String(localized: "ShuttleBar – nessun tunnel attivo")
        case .connecting: tip = String(localized: "ShuttleBar – connessione in corso")
        case .connected: tip = String(localized: "ShuttleBar – tunnel attivi")
        case .error: tip = String(localized: "ShuttleBar – errore di connessione")
        }
        statusItem?.button?.toolTip = tip
    }

    @objc private func togglePopover(_ sender: Any?) {
        guard let button = statusItem?.button else { return }
        if popover.isShown {
            closePopover()
        } else {
            manager.refreshEnvironment()
            popover.show(relativeTo: button.bounds, of: button, preferredEdge: .minY)
            popover.contentViewController?.view.window?.makeKey()
        }
    }

    private func closePopover() {
        popover.performClose(nil)
    }

    func applicationShouldTerminate(_ sender: NSApplication) -> NSApplication.TerminateReply {
        guard manager.hasRunningProcesses else { return .terminateNow }
        // Ferma i tunnel (il firewall viene ripristinato) ma ricorda quali erano accesi.
        DispatchQueue.main.async { [manager] in
            manager.stopAllForQuit()
            NSApp.reply(toApplicationShouldTerminate: true)
        }
        return .terminateLater
    }
}

/// Finestre dell'app (gestite in AppKit perché l'app vive nella barra di stato).
@MainActor
final class WindowManager: NSObject, NSWindowDelegate {
    static let shared = WindowManager()

    private var connectionsWindow: NSWindow?
    private var aboutWindow: NSWindow?

    /// Apre la finestra Connessioni; con `log` mostra il registro della connessione indicata.
    func showConnections(select id: UUID? = nil, createNew: Bool = false, general: Bool = false, log: Bool = false) {
        let nav = ConnectionsNavigation.shared
        if log || id != nil || createNew {
            nav.detailTab = log ? .log : .configuration
        }
        if createNew {
            nav.selection = .profile(ProfileStore.shared.addNew().id)
        } else if let id {
            nav.selection = .profile(id)
        } else if general {
            nav.selection = .general
        } else if nav.selection == nil {
            nav.selection = ProfileStore.shared.profiles.first.map { .profile($0.id) } ?? .general
        }

        if connectionsWindow == nil {
            let view = ConnectionsView()
                .environmentObject(TunnelManager.shared)
                .environmentObject(ProfileStore.shared)
            let window = makeWindow(title: String(localized: "Connessioni ShuttleBar"), content: view,
                                    size: NSSize(width: 880, height: 600), resizable: true)
            window.setFrameAutosaveName("ConnectionsWindow")
            connectionsWindow = window
        }
        present(connectionsWindow!)
    }

    func showAbout() {
        if aboutWindow == nil {
            aboutWindow = makeWindow(title: String(localized: "Informazioni su ShuttleBar"), content: AboutView(),
                                     size: NSSize(width: 380, height: 420), resizable: false)
        }
        present(aboutWindow!)
    }

    private func makeWindow<V: View>(title: String, content: V, size: NSSize, resizable: Bool) -> NSWindow {
        var style: NSWindow.StyleMask = [.titled, .closable, .miniaturizable]
        if resizable { style.insert(.resizable) }
        let window = NSWindow(contentRect: NSRect(origin: .zero, size: size), styleMask: style,
                              backing: .buffered, defer: false)
        window.title = title
        window.contentViewController = NSHostingController(rootView: content)
        window.isReleasedWhenClosed = false
        window.delegate = self
        window.center()
        return window
    }

    private func present(_ window: NSWindow) {
        // Mentre una finestra è aperta l'app compare nel Dock e in ⌘⇥.
        NSApp.setActivationPolicy(.regular)
        window.makeKeyAndOrderFront(nil)
        NSApp.activate(ignoringOtherApps: true)
    }

    func windowWillClose(_ notification: Notification) {
        DispatchQueue.main.async {
            let anyVisible = [self.connectionsWindow, self.aboutWindow].contains { $0?.isVisible == true }
            if !anyVisible {
                NSApp.setActivationPolicy(.accessory)
                ProfileStore.shared.removeIncompleteNewProfiles()
            }
        }
    }
}

/// Risposta ai clic sulle notifiche: apre il registro della connessione interessata.
final class NotificationHandler: NSObject, UNUserNotificationCenterDelegate {
    static let shared = NotificationHandler()
    static let profileKey = "profile"

    func userNotificationCenter(_ center: UNUserNotificationCenter, didReceive response: UNNotificationResponse,
                                withCompletionHandler completionHandler: @escaping () -> Void) {
        let value = response.notification.request.content.userInfo[Self.profileKey] as? String
        if let id = value.flatMap(UUID.init(uuidString:)) {
            DispatchQueue.main.async {
                WindowManager.shared.showConnections(select: id, log: true)
            }
        }
        completionHandler()
    }
}
