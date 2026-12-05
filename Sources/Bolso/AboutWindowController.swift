import AppKit
import SwiftUI

@MainActor
final class AboutWindowController {
    private var window: NSWindow?

    func show() {
        let window = existingOrNewWindow()
        window.center()
        NSApp.activate(ignoringOtherApps: true)
        window.makeKeyAndOrderFront(nil)
    }

    private func existingOrNewWindow() -> NSWindow {
        if let window {
            return window
        }

        let rootView = AboutView { [weak self] in
            self?.window?.close()
        }
        let hostingController = NSHostingController(rootView: rootView)
        let window = NSWindow(contentViewController: hostingController)

        window.title = UIStrings.About.windowTitle
        window.styleMask = [.titled, .closable]
        window.isReleasedWhenClosed = false
        window.isMovableByWindowBackground = true
        window.setContentSize(
            NSSize(
                width: Theme.Layout.aboutWindowWidth,
                height: Theme.Layout.aboutWindowHeight
            )
        )
        window.center()

        self.window = window
        return window
    }
}
