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

        do {
            switch request.action {
            case "new-txt":
                try fileActions.createTextFile(in: requiredTarget(request))
            case "new-docx":
                try fileActions.createWordFile(in: requiredTarget(request))
            case "new-xlsx":
                try fileActions.createExcelFile(in: requiredTarget(request))
            case "open-terminal":
                try fileActions.openTerminal(at: requiredTarget(request))
            case "open-vscode":
                try fileActions.open(request.items, with: .visualStudioCode)
            case "open-trae":
                try fileActions.open(request.items, with: .trae)
            case "open-idea":
                try fileActions.open(request.items, with: .intelliJIdea)
            case "move-desktop":
                try fileActions.transfer(request.items, to: .desktopDirectory, operation: .move)
            case "move-documents":
                try fileActions.transfer(request.items, to: .documentDirectory, operation: .move)
            case "move-downloads":
                try fileActions.transfer(request.items, to: .downloadsDirectory, operation: .move)
            case "copy-desktop":
                try fileActions.transfer(request.items, to: .desktopDirectory, operation: .copy)
            case "copy-documents":
                try fileActions.transfer(request.items, to: .documentDirectory, operation: .copy)
            case "copy-downloads":
                try fileActions.transfer(request.items, to: .downloadsDirectory, operation: .copy)
            case "move-choose":
                try fileActions.chooseDestinationAndTransfer(request.items, operation: .move)
            case "copy-choose":
                try fileActions.chooseDestinationAndTransfer(request.items, operation: .copy)
            case "toggle-hidden":
                try fileActions.toggleHiddenFiles()
            case "cut":
                try fileActions.cut(request.items)
            case "paste":
                try fileActions.paste(into: requiredTarget(request))
            default:
                break
            }
        } catch {
            present(error)
        }
    }

    private func requiredTarget(_ request: ActionRequest) throws -> URL {
        guard let target = request.target else {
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

