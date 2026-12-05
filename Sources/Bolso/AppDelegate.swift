import AppKit
import Combine
import BolsoCore

@MainActor
final class AppDelegate: NSObject, NSApplicationDelegate {
    private var statusItem: NSStatusItem!
    private var popoverController: PopoverController!
    private var store: ClipStore!
    private var monitor: PasteboardMonitor!
    private var cancellables = Set<AnyCancellable>()

    private let settings = AppSettings()

    func applicationDidFinishLaunching(_ notification: Notification) {
        NSApp.setActivationPolicy(.accessory)

        do {
            try AppPaths.ensureDirectories()
            store = try ClipStore(
                databaseURL: AppPaths.databaseURL,
                imagesDirectory: AppPaths.imagesDirectory,
                historyLimit: settings.historyLimit
            )
        } catch {
            presentFatalError(error)
            return
        }

        configureLoginItemIfNeeded()

        monitor = PasteboardMonitor(store: store, settings: settings)
        popoverController = PopoverController(store: store, settings: settings, monitor: monitor)

        setupStatusItem()
        monitor.start()

        // Hook de desenvolvimento para validar a interface sem clicar na barra.
        if ProcessInfo.processInfo.environment["BOLSO_SHOW_ON_LAUNCH"] == "1" {
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.8) { [weak self] in
                guard let self else { return }
                self.popoverController.show(relativeTo: self.statusItem.button)
            }
        }
    }

    func applicationWillTerminate(_ notification: Notification) {
        monitor?.stop()
    }

    // MARK: - Barra de menus

    private func setupStatusItem() {
        statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)
        guard let button = statusItem.button else { return }

        let image = NSImage(
            systemSymbolName: "doc.on.clipboard",
            accessibilityDescription: "Bolso"
        )
        image?.isTemplate = true
        button.image = image
        button.toolTip = "Bolso — gerenciador de área de transferência"
        button.target = self
        button.action = #selector(statusItemClicked(_:))
        button.sendAction(on: [.leftMouseUp, .rightMouseUp])

        settings.$isPaused
            .receive(on: RunLoop.main)
            .sink { [weak self] paused in
                self?.statusItem.button?.appearsDisabled = paused
            }
            .store(in: &cancellables)
    }

    @objc private func statusItemClicked(_ sender: NSStatusBarButton) {
        if NSApp.currentEvent?.type == .rightMouseUp {
            showStatusMenu()
        } else {
            popoverController.toggle(relativeTo: sender)
        }
    }

    private func showStatusMenu() {
        let menu = NSMenu()

        let openItem = NSMenuItem(
            title: "Abrir Bolso",
            action: #selector(openPopover),
            keyEquivalent: ""
        )
        openItem.target = self
        menu.addItem(openItem)

        let pauseItem = NSMenuItem(
            title: settings.isPaused ? "Retomar captura" : "Pausar captura",
            action: #selector(togglePause),
            keyEquivalent: ""
        )
        pauseItem.target = self
        menu.addItem(pauseItem)

        let loginItem = NSMenuItem(
            title: "Iniciar com o sistema",
            action: #selector(toggleLoginItem),
            keyEquivalent: ""
        )
        loginItem.target = self
        loginItem.state = settings.launchAtLogin ? .on : .off
        menu.addItem(loginItem)

        menu.addItem(.separator())

        let quitItem = NSMenuItem(
            title: "Sair do Bolso",
            action: #selector(quit),
            keyEquivalent: "q"
        )
        quitItem.target = self
        menu.addItem(quitItem)

        statusItem.menu = menu
        statusItem.button?.performClick(nil)
        statusItem.menu = nil
    }

    @objc private func openPopover() {
        popoverController.show(relativeTo: statusItem.button)
    }

    @objc private func togglePause() {
        settings.setPaused(!settings.isPaused)
    }

    @objc private func toggleLoginItem() {
        try? LoginItemManager.setEnabled(!settings.launchAtLogin)
        settings.refreshLaunchAtLogin()
    }

    @objc private func quit() {
        NSApp.terminate(nil)
    }

    // MARK: - Inicialização

    private func configureLoginItemIfNeeded() {
        // Em execuções de desenvolvimento (swift run), não cria itens de login.
        guard Bundle.main.bundleURL.pathExtension == "app" else { return }
        guard ProcessInfo.processInfo.environment["BOLSO_SKIP_LOGIN_ITEM"] != "1" else { return }

        if !settings.didConfigureLoginItem {
            try? LoginItemManager.setEnabled(true)
            settings.didConfigureLoginItem = LoginItemManager.isEnabled
        }
        settings.refreshLaunchAtLogin()
    }

    private func presentFatalError(_ error: Error) {
        let alert = NSAlert()
        alert.alertStyle = .critical
        alert.messageText = "Não foi possível iniciar o Bolso"
        alert.informativeText = error.localizedDescription
        alert.addButton(withTitle: "Sair")
        NSApp.activate(ignoringOtherApps: true)
        alert.runModal()
        NSApp.terminate(nil)
    }
}
