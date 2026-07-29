import AppKit

enum ExternalApplication {
    case visualStudioCode
    case trae
    case intelliJIdea

    var displayName: String {
        switch self {
        case .visualStudioCode:
            "Visual Studio Code"
        case .trae:
            "Trae"
        case .intelliJIdea:
            "IntelliJ IDEA"
        }
    }

    var bundleIdentifiers: [String] {
        switch self {
        case .visualStudioCode:
            ["com.microsoft.VSCode", "com.microsoft.VSCodeInsiders"]
        case .trae:
            ["com.trae.app", "com.bytedance.trae"]
        case .intelliJIdea:
            ["com.jetbrains.intellij", "com.jetbrains.intellij.ce"]
        }
    }

    var applicationNames: [String] {
        switch self {
        case .visualStudioCode:
            ["Visual Studio Code", "Visual Studio Code - Insiders"]
        case .trae:
            ["Trae"]
        case .intelliJIdea:
            ["IntelliJ IDEA", "IntelliJ IDEA CE"]
        }
    }
}

enum AppLocator {
    static func locate(_ application: ExternalApplication) -> URL? {
        for bundleIdentifier in application.bundleIdentifiers {
            if let url = NSWorkspace.shared.urlForApplication(withBundleIdentifier: bundleIdentifier) {
                return url
            }
        }

        let roots = [
            URL(fileURLWithPath: "/Applications", isDirectory: true),
            FileManager.default.homeDirectoryForCurrentUser
                .appendingPathComponent("Applications", isDirectory: true)
        ]

        for root in roots {
            for name in application.applicationNames {
                let exact = root.appendingPathComponent("\(name).app", isDirectory: true)
                if FileManager.default.fileExists(atPath: exact.path) {
                    return exact
                }
            }
        }

        return nil
    }
}

