import AppKit

enum ServiceManager {
    private static let launchServicesRegister = URL(
        fileURLWithPath: "/System/Library/Frameworks/CoreServices.framework/Frameworks/LaunchServices.framework/Support/lsregister"
    )

    /// 强制 Launch Services 重新扫描当前 App 中声明的 NSServices。
    @discardableResult
    static func refresh(force: Bool = false) -> Bool {
        let registered = registerApplicationBundle()

        if force {
            restartServicesDaemon()
        }

        NSUpdateDynamicServices()
        return registered
    }

    private static func registerApplicationBundle() -> Bool {
        guard FileManager.default.isExecutableFile(
            atPath: launchServicesRegister.path
        ) else {
            return false
        }

        let process = Process()
        process.executableURL = launchServicesRegister
        process.arguments = ["-f", Bundle.main.bundlePath]

        do {
            try process.run()
            process.waitUntilExit()
            return process.terminationStatus == 0
        } catch {
            return false
        }
    }

    private static func restartServicesDaemon() {
        let process = Process()
        process.executableURL = URL(fileURLWithPath: "/usr/bin/killall")
        process.arguments = ["pbs"]
        do {
            try process.run()
            process.waitUntilExit()
        } catch {
            // NSUpdateDynamicServices 仍会作为兜底执行。
        }
    }
}
