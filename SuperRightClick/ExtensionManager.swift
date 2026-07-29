import AppKit

enum ExtensionManager {
    static let extensionBundleIdentifier = "com.forevercpu.SuperRightClick.FinderExtension"

    static func registerExtension() {
        guard let extensionURL else {
            return
        }
        run("/usr/bin/pluginkit", ["-a", extensionURL.path])
    }

    static func enableAndRestartFinder() {
        registerExtension()
        run("/usr/bin/pluginkit", ["-e", "use", "-i", extensionBundleIdentifier])
        run("/usr/bin/killall", ["Finder"])
    }

    static func registrationStatus() -> String {
        let result = runWithOutput(
            "/usr/bin/pluginkit",
            ["-m", "-v", "-i", extensionBundleIdentifier]
        )

        guard result.status == 0, !result.output.isEmpty else {
            return "未注册"
        }
        if result.output.contains("+") {
            return "已启用"
        }
        if result.output.contains("-") {
            return "已注册但未启用"
        }
        return "已注册"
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
        runWithOutput(executable, arguments).status
    }

    private static func runWithOutput(
        _ executable: String,
        _ arguments: [String]
    ) -> (status: Int32, output: String) {
        let process = Process()
        let pipe = Pipe()
        process.executableURL = URL(fileURLWithPath: executable)
        process.arguments = arguments
        process.standardOutput = pipe
        process.standardError = pipe

        do {
            try process.run()
            process.waitUntilExit()
            let data = pipe.fileHandleForReading.readDataToEndOfFile()
            let output = String(data: data, encoding: .utf8) ?? ""
            return (process.terminationStatus, output)
        } catch {
            return (-1, "")
        }
    }

    private static var extensionURL: URL? {
        Bundle.main.builtInPlugInsURL?
            .appendingPathComponent("SuperRightClickFinder.appex", isDirectory: true)
    }
}
