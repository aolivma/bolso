import AppKit
import BolsoCore

@main
struct BolsoMain {
    @MainActor
    static func main() {
        let instanceLock = SingleInstanceLock(url: AppPaths.lockURL)
        guard instanceLock != nil else {
            exit(0)
        }

        let application = NSApplication.shared
        let delegate = AppDelegate()
        application.delegate = delegate
        application.setActivationPolicy(.accessory)

        withExtendedLifetime(instanceLock) {
            withExtendedLifetime(delegate) {
                application.run()
            }
        }
    }
}
