import Foundation
import Combine

@MainActor
public final class AppSettings: ObservableObject {
    private enum Keys {
        static let historyLimit = "com.bolso.historyLimit"
        static let isPaused = "com.bolso.capturePaused"
        static let didConfigureLoginItem = "com.bolso.didConfigureLoginItem"
    }

    private let defaults: UserDefaults

    @Published public private(set) var historyLimit: Int
    @Published public private(set) var isPaused: Bool
    @Published public private(set) var launchAtLogin: Bool

    public init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        let storedLimit = defaults.integer(forKey: Keys.historyLimit)
        self.historyLimit = storedLimit >= 500 ? storedLimit : 500
        self.isPaused = defaults.bool(forKey: Keys.isPaused)
        self.launchAtLogin = LoginItemManager.isEnabled
    }

    public var didConfigureLoginItem: Bool {
        get { defaults.bool(forKey: Keys.didConfigureLoginItem) }
        set { defaults.set(newValue, forKey: Keys.didConfigureLoginItem) }
    }

    public func setHistoryLimit(_ value: Int) {
        let clamped = max(500, value)
        historyLimit = clamped
        defaults.set(clamped, forKey: Keys.historyLimit)
    }

    public func setPaused(_ value: Bool) {
        isPaused = value
        defaults.set(value, forKey: Keys.isPaused)
    }

    public func refreshLaunchAtLogin() {
        launchAtLogin = LoginItemManager.isEnabled
    }
}
