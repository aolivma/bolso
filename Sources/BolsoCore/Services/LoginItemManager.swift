import Foundation
import ServiceManagement

public enum LoginItemManager {
    public static let launchAgentLabel = "com.bolso.app.login"

    public static var launchAgentURL: URL {
        FileManager.default.homeDirectoryForCurrentUser
            .appendingPathComponent("Library/LaunchAgents/\(launchAgentLabel).plist")
    }

    public static var isEnabled: Bool {
        if #available(macOS 13.0, *), SMAppService.mainApp.status == .enabled {
            return true
        }
        return FileManager.default.fileExists(atPath: launchAgentURL.path)
    }

    /// Tenta o mecanismo nativo; se o build local não permitir, usa um LaunchAgent.
    public static func setEnabled(_ enabled: Bool) throws {
        if enabled {
            if #available(macOS 13.0, *) {
                do {
                    try SMAppService.mainApp.register()
                    if SMAppService.mainApp.status == .enabled {
                        removeLaunchAgent()
                        return
                    }
                } catch {
                    // Fallback abaixo.
                }
            }
            try installLaunchAgent()
        } else {
            if #available(macOS 13.0, *) {
                try? SMAppService.mainApp.unregister()
            }
            removeLaunchAgent()
        }
    }

    private static func installLaunchAgent() throws {
        let executablePath = Bundle.main.executableURL?.resolvingSymlinksInPath().path
            ?? CommandLine.arguments.first
            ?? "/Applications/Bolso.app/Contents/MacOS/Bolso"

        let plist: [String: Any] = [
            "Label": launchAgentLabel,
            "ProgramArguments": [executablePath],
            "RunAtLoad": true,
            "ProcessType": "Interactive",
            "LimitLoadToSessionType": "Aqua"
        ]

        let data = try PropertyListSerialization.data(fromPropertyList: plist, format: .xml, options: 0)
        let url = launchAgentURL
        try FileManager.default.createDirectory(
            at: url.deletingLastPathComponent(),
            withIntermediateDirectories: true
        )
        try data.write(to: url, options: .atomic)
    }

    private static func removeLaunchAgent() {
        try? FileManager.default.removeItem(at: launchAgentURL)
    }
}
