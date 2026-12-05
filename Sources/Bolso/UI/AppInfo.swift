import Foundation

/// Informações de versão exibidas na interface.
enum AppInfo {
    static let fallbackVersion = "2.0.0"
    static let fallbackBuild = "2"

    static var version: String {
        string(for: "CFBundleShortVersionString") ?? fallbackVersion
    }

    static var build: String {
        string(for: "CFBundleVersion") ?? fallbackBuild
    }

    static var versionDisplay: String {
        "Versão \(version) (build \(build))"
    }

    static var settingsMenuTitle: String {
        "\(UIStrings.App.name) \(version)"
    }

    private static func string(for key: String) -> String? {
        guard let value = Bundle.main.object(forInfoDictionaryKey: key) as? String,
              !value.isEmpty
        else {
            return nil
        }
        return value
    }
}
