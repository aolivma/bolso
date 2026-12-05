import AppKit
import SwiftUI
import BolsoCore

@MainActor
final class PopoverController: NSObject, NSPopoverDelegate {
    private let popover: NSPopover
    private let viewModel: ClipboardViewModel
    private var escapeMonitor: Any?
    private var previousApplication: NSRunningApplication?
    private var lastCloseDate: Date?

    init(
        store: ClipStore,
        settings: AppSettings,
        monitor: PasteboardMonitor,
        onShowAbout: @escaping () -> Void
    ) {
        let popover = NSPopover()
        self.popover = popover
        self.viewModel = ClipboardViewModel(store: store, settings: settings, monitor: monitor)
        super.init()

        popover.contentSize = NSSize(
            width: Theme.Layout.popoverWidth,
            height: Theme.Layout.popoverHeight
        )
        popover.behavior = .transient
        popover.animates = true
        popover.delegate = self

        let rootView = ClipboardPopoverView(
            viewModel: viewModel,
            onShowAbout: onShowAbout,
            onClose: { [weak self] in self?.closeAndRestoreFocus() }
        )
        popover.contentViewController = NSHostingController(rootView: rootView)
    }

    func toggle(relativeTo button: NSStatusBarButton?) {
        if popover.isShown {
            closeAndRestoreFocus()
            return
        }

        // O popover transiente pode fechar no mouseDown do próprio ícone;
        // evita reabrir imediatamente no mouseUp.
        if let lastCloseDate, Date().timeIntervalSince(lastCloseDate) < Theme.Timing.popoverReopenGuard {
            return
        }

        show(relativeTo: button)
    }

    func show(relativeTo button: NSStatusBarButton?) {
        guard let button else { return }

        let frontmost = NSWorkspace.shared.frontmostApplication
        if frontmost?.bundleIdentifier != Bundle.main.bundleIdentifier {
            previousApplication = frontmost
        }

        viewModel.prepareForPresentation()
        NSApp.activate(ignoringOtherApps: true)
        popover.show(relativeTo: button.bounds, of: button, preferredEdge: .minY)
        popover.contentViewController?.view.window?.makeKey()
        installEscapeMonitor()
    }

    func close() {
        popover.performClose(nil)
    }

    /// Fecha e devolve o foco ao app que estava em uso antes de abrir o Bolso.
    func closeAndRestoreFocus() {
        popover.performClose(nil)

        if let previousApplication,
           previousApplication.bundleIdentifier != Bundle.main.bundleIdentifier,
           !previousApplication.isTerminated {
            previousApplication.activate(options: [.activateIgnoringOtherApps])
        }
        previousApplication = nil
    }

    func popoverDidClose(_ notification: Notification) {
        lastCloseDate = Date()
        removeEscapeMonitor()
    }

    private func installEscapeMonitor() {
        guard escapeMonitor == nil else { return }

        escapeMonitor = NSEvent.addLocalMonitorForEvents(matching: .keyDown) { [weak self] event in
            guard let self, event.keyCode == 53 else { return event }

            if self.viewModel.taggingItem != nil {
                self.viewModel.taggingItem = nil
            } else {
                self.closeAndRestoreFocus()
            }
            return nil
        }
    }

    private func removeEscapeMonitor() {
        if let escapeMonitor {
            NSEvent.removeMonitor(escapeMonitor)
        }
        escapeMonitor = nil
    }
}
