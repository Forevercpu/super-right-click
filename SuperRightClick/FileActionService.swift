import AppKit
import Foundation

@MainActor
final class FileActionService {
    enum TransferOperation {
        case move
        case copy
    }

    private let fileManager = FileManager.default
    private let cutStore = CutStore()
    private let officeBuilder = OfficeTemplateBuilder()

    func createTextFile(in directory: URL) throws {
        let destination = uniqueURL(
            in: normalizedDirectory(directory),
            baseName: "新建文本文档",
            extension: "txt"
        )
        guard fileManager.createFile(atPath: destination.path, contents: Data()) else {
            throw FileActionError.couldNotCreateFile(destination.lastPathComponent)
        }
    }

    func createWordFile(in directory: URL) throws {
        let destination = uniqueURL(
            in: normalizedDirectory(directory),
            baseName: "新建 Word 文档",
            extension: "docx"
        )
        try officeBuilder.createWordDocument(at: destination)
    }

    func createExcelFile(in directory: URL) throws {
        let destination = uniqueURL(
            in: normalizedDirectory(directory),
            baseName: "新建 Excel 工作表",
            extension: "xlsx"
        )
        try officeBuilder.createExcelWorkbook(at: destination)
    }

    func copyPaths(_ items: [URL]) throws {
        try copyText(
            from: items,
            transform: \.path
        )
    }

    func copyNames(_ items: [URL]) throws {
        try copyText(
            from: items,
            transform: \.lastPathComponent
        )
    }

    func openTerminal(at url: URL) throws {
        let directory = normalizedDirectory(url)
        guard let terminalURL = NSWorkspace.shared.urlForApplication(
            withBundleIdentifier: "com.apple.Terminal"
        ) else {
            throw FileActionError.terminalNotFound
        }

        let configuration = NSWorkspace.OpenConfiguration()
        configuration.activates = true
        NSWorkspace.shared.open(
            [directory],
            withApplicationAt: terminalURL,
            configuration: configuration
        )
    }

    func open(_ urls: [URL], with application: ExternalApplication) throws {
        guard !urls.isEmpty else {
            throw FileActionError.noSelectedItems
        }
        guard let applicationURL = AppLocator.locate(application) else {
            throw FileActionError.applicationNotFound(application.displayName)
        }

        let configuration = NSWorkspace.OpenConfiguration()
        configuration.activates = true
        NSWorkspace.shared.open(
            urls,
            withApplicationAt: applicationURL,
            configuration: configuration
        )
    }

    func transfer(
        _ items: [URL],
        to searchPath: FileManager.SearchPathDirectory,
        operation: TransferOperation
    ) throws {
        let destination = try fileManager.url(
            for: searchPath,
            in: .userDomainMask,
            appropriateFor: nil,
            create: true
        )
        try transfer(items, to: destination, operation: operation)
    }

    func chooseDestinationAndTransfer(
        _ items: [URL],
        operation: TransferOperation
    ) throws {
        guard !items.isEmpty else {
            throw FileActionError.noSelectedItems
        }

        NSApplication.shared.activate(ignoringOtherApps: true)

        let panel = NSOpenPanel()
        panel.title = operation == .move ? "选择移动目标目录" : "选择复制目标目录"
        panel.prompt = operation == .move ? "移动到这里" : "复制到这里"
        panel.canChooseDirectories = true
        panel.canChooseFiles = false
        panel.allowsMultipleSelection = false
        panel.canCreateDirectories = true

        guard panel.runModal() == .OK, let destination = panel.url else {
            return
        }

        try transfer(items, to: destination, operation: operation)
    }

    func cut(_ items: [URL]) throws {
        guard !items.isEmpty else {
            throw FileActionError.noSelectedItems
        }
        try cutStore.save(items)
    }

    func paste(into directory: URL) throws {
        let items = try cutStore.load()
        guard !items.isEmpty else {
            throw FileActionError.noCutItems
        }

        try transfer(items, to: normalizedDirectory(directory), operation: .move)
        cutStore.clear()
    }

    func toggleHiddenFiles() throws {
        let readResult = try SystemCommand.run(
            "/usr/bin/defaults",
            arguments: ["read", "com.apple.finder", "AppleShowAllFiles"]
        )
        let currentValue = readResult.output
            .trimmingCharacters(in: .whitespacesAndNewlines)
            .lowercased()
        let isVisible = ["1", "true", "yes"].contains(currentValue)

        let writeResult = try SystemCommand.run(
            "/usr/bin/defaults",
            arguments: [
                "write",
                "com.apple.finder",
                "AppleShowAllFiles",
                "-bool",
                isVisible ? "false" : "true"
            ]
        )
        guard writeResult.status == 0 else {
            throw FileActionError.commandFailed("defaults")
        }

        _ = try? SystemCommand.run("/usr/bin/killall", arguments: ["Finder"])
    }

    private func copyText(
        from items: [URL],
        transform: KeyPath<URL, String>
    ) throws {
        guard !items.isEmpty else {
            throw FileActionError.noSelectedItems
        }

        let text = items
            .map { $0[keyPath: transform] }
            .joined(separator: "\n")
        let pasteboard = NSPasteboard.general
        pasteboard.clearContents()
        pasteboard.setString(text, forType: .string)
    }

    private func transfer(
        _ items: [URL],
        to destinationDirectory: URL,
        operation: TransferOperation
    ) throws {
        guard !items.isEmpty else {
            throw FileActionError.noSelectedItems
        }

        let destinationDirectory = normalizedDirectory(destinationDirectory)
        try fileManager.createDirectory(
            at: destinationDirectory,
            withIntermediateDirectories: true
        )

        for source in items {
            let sourceParent = source.deletingLastPathComponent().standardizedFileURL
            if operation == .move,
               sourceParent == destinationDirectory.standardizedFileURL {
                continue
            }

            let destination = uniqueURL(
                in: destinationDirectory,
                fileName: source.lastPathComponent
            )

            switch operation {
            case .move:
                try fileManager.moveItem(at: source, to: destination)
            case .copy:
                try fileManager.copyItem(at: source, to: destination)
            }
        }
    }

    private func normalizedDirectory(_ url: URL) -> URL {
        var isDirectory: ObjCBool = false
        if fileManager.fileExists(atPath: url.path, isDirectory: &isDirectory),
           isDirectory.boolValue {
            return url
        }
        return url.deletingLastPathComponent()
    }

    private func uniqueURL(
        in directory: URL,
        baseName: String,
        extension pathExtension: String
    ) -> URL {
        let fileName = "\(baseName).\(pathExtension)"
        return uniqueURL(in: directory, fileName: fileName)
    }

    private func uniqueURL(in directory: URL, fileName: String) -> URL {
        let initial = directory.appendingPathComponent(fileName)
        guard fileManager.fileExists(atPath: initial.path) else {
            return initial
        }

        let source = URL(fileURLWithPath: fileName)
        let pathExtension = source.pathExtension
        let baseName = source.deletingPathExtension().lastPathComponent

        for index in 2...10_000 {
            let suffix = pathExtension.isEmpty
                ? "\(baseName) \(index)"
                : "\(baseName) \(index).\(pathExtension)"
            let candidate = directory.appendingPathComponent(suffix)
            if !fileManager.fileExists(atPath: candidate.path) {
                return candidate
            }
        }

        return directory.appendingPathComponent("\(UUID().uuidString)-\(fileName)")
    }
}
