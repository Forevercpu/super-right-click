import AppKit

@MainActor
final class ActionRouter {
    static let shared = ActionRouter()

    private let fileActions = FileActionService()

    private init() {}

    func handle(_ url: URL) {
        guard let request = ActionRequest(url: url) else {
            return
        }

        handle(
            action: request.action,
            items: request.items,
            target: request.target
        )
    }

    func handle(action: String, items: [URL], target: URL?) {
        do {
            switch action {
            case "new-txt":
                try fileActions.createTextFile(in: requiredTarget(target))
            case "new-docx":
                try fileActions.createWordFile(in: requiredTarget(target))
            case "new-xlsx":
                try fileActions.createExcelFile(in: requiredTarget(target))
            case "copy-path":
                try fileActions.copyPaths(items)
            case "copy-name":
                try fileActions.copyNames(items)
            case "open-terminal":
                try fileActions.openTerminal(at: requiredTarget(target))
            case "open-vscode":
                try fileActions.open(items, with: .visualStudioCode)
            case "open-trae":
                try fileActions.open(items, with: .trae)
            case "open-idea":
                try fileActions.open(items, with: .intelliJIdea)
            case "move-desktop":
                try fileActions.transfer(items, to: .desktopDirectory, operation: .move)
            case "move-documents":
                try fileActions.transfer(items, to: .documentDirectory, operation: .move)
            case "move-downloads":
                try fileActions.transfer(items, to: .downloadsDirectory, operation: .move)
            case "copy-desktop":
                try fileActions.transfer(items, to: .desktopDirectory, operation: .copy)
            case "copy-documents":
                try fileActions.transfer(items, to: .documentDirectory, operation: .copy)
            case "copy-downloads":
                try fileActions.transfer(items, to: .downloadsDirectory, operation: .copy)
            case "move-choose":
                try fileActions.chooseDestinationAndTransfer(items, operation: .move)
            case "copy-choose":
                try fileActions.chooseDestinationAndTransfer(items, operation: .copy)
            case "toggle-hidden":
                try fileActions.toggleHiddenFiles()
            case "cut":
                try fileActions.cut(items)
            case "paste":
                try fileActions.paste(into: requiredTarget(target))
            default:
                break
            }
        } catch {
            present(error)
        }
    }

    private func requiredTarget(_ target: URL?) throws -> URL {
        guard let target else {
            throw FileActionError.missingTarget
        }
        return target
    }

    private func present(_ error: Error) {
        NSApplication.shared.activate(ignoringOtherApps: true)

        let alert = NSAlert()
        alert.alertStyle = .warning
        alert.messageText = "操作没有完成"
        alert.informativeText = error.localizedDescription
        alert.addButton(withTitle: "知道了")
        alert.runModal()
    }
}
