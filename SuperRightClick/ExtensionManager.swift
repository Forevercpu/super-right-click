import AppKit

enum ExtensionManager {
    static let extensionBundleIdentifier = "com.forevercpu.SuperRightClick.FinderExtension"

    static func enableAndRestartFinder() {
        run("/usr/bin/pluginkit", ["-e", "use", "-i", extensionBundleIdentifier])
        run("/usr/bin/killall", ["Finder"])
    }

    static func openSystemSettings() {
        let candidates = [
            "x-apple.systempreferences:com.apple.LoginItems-Settings.extension",
            "x-apple.systempreferences:com.apple.ExtensionsPreferences"
        ]

        for candidate in candidates {
            guard let url = URL(string: candidate) else { continue }
            if NSWorkspace.shared.open(url) {
                return
            }
        }
    }

    @discardableResult
    private static func run(_ executable: String, _ arguments: [String]) -> Int32 {
        let process = Process()
        process.executableURL = URL(fileURLWithPath: executable)
        process.arguments = arguments

        do {
            try process.run()
            process.waitUntilExit()
            return process.terminationStatus
        } catch {
            return -1
        }
    }
}

