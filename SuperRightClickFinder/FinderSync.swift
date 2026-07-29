import AppKit
import FinderSync

final class FinderSync: FIFinderSync {
    private let finderController = FIFinderSyncController.default()

    override init() {
        super.init()

        // 监听根目录可覆盖用户目录、外接磁盘以及 Finder 中的大多数位置。
        finderController.directoryURLs = [
            URL(fileURLWithPath: "/", isDirectory: true)
        ]
    }

    override func menu(for menuKind: FIMenuKind) -> NSMenu? {
        let selection = selectedItems()
        let hasSelection = !selection.isEmpty

        let menu = NSMenu(title: "")
        let root = NSMenuItem(title: "SuperRightClick", action: nil, keyEquivalent: "")
        let rootMenu = NSMenu(title: "SuperRightClick")

        rootMenu.addItem(submenuItem(title: "新建文件", menu: newFileMenu()))
        rootMenu.addItem(submenuItem(title: "复制", menu: copyInfoMenu()))
        rootMenu.addItem(item("在终端中打开", #selector(openTerminal(_:))))
        rootMenu.addItem(submenuItem(title: "使用应用打开", menu: openWithMenu()))
        rootMenu.addItem(submenuItem(
            title: "快速移动到",
            menu: transferMenu(operation: .move),
            enabled: hasSelection
        ))
        rootMenu.addItem(submenuItem(
            title: "快速复制到",
            menu: transferMenu(operation: .copy),
            enabled: hasSelection
        ))
        rootMenu.addItem(item("切换隐藏文件显示", #selector(toggleHiddenFiles(_:))))

        let cutItem = item("剪切", #selector(cutItems(_:)))
        cutItem.isEnabled = hasSelection
        rootMenu.addItem(cutItem)
        rootMenu.addItem(item("粘贴", #selector(pasteItems(_:))))

        root.submenu = rootMenu
        menu.addItem(root)
        return menu
    }

    // MARK: - 新建文件

    @objc private func newTextFile(_ sender: Any?) {
        send("new-txt", target: targetDirectory())
    }

    @objc private func newWordFile(_ sender: Any?) {
        send("new-docx", target: targetDirectory())
    }

    @objc private func newExcelFile(_ sender: Any?) {
        send("new-xlsx", target: targetDirectory())
    }

    // MARK: - 复制信息

    @objc private func copyPaths(_ sender: Any?) {
        let text = selectedOrTargetedItems()
            .map(\.path)
            .joined(separator: "\n")
        writeToPasteboard(text)
    }

    @objc private func copyNames(_ sender: Any?) {
        let text = selectedOrTargetedItems()
            .map(\.lastPathComponent)
            .joined(separator: "\n")
        writeToPasteboard(text)
    }

    // MARK: - 打开

    @objc private func openTerminal(_ sender: Any?) {
        send("open-terminal", target: targetDirectory())
    }

    @objc private func openInVSCode(_ sender: Any?) {
        send("open-vscode", items: selectedOrTargetedItems())
    }

    @objc private func openInTrae(_ sender: Any?) {
        send("open-trae", items: selectedOrTargetedItems())
    }

    @objc private func openInIDEA(_ sender: Any?) {
        send("open-idea", items: selectedOrTargetedItems())
    }

    // MARK: - 移动

    @objc private func moveToDesktop(_ sender: Any?) {
        send("move-desktop", items: selectedItems())
    }

    @objc private func moveToDocuments(_ sender: Any?) {
        send("move-documents", items: selectedItems())
    }

    @objc private func moveToDownloads(_ sender: Any?) {
        send("move-downloads", items: selectedItems())
    }

    @objc private func moveToChosenDirectory(_ sender: Any?) {
        send("move-choose", items: selectedItems())
    }

    // MARK: - 复制文件

    @objc private func copyToDesktop(_ sender: Any?) {
        send("copy-desktop", items: selectedItems())
    }

    @objc private func copyToDocuments(_ sender: Any?) {
        send("copy-documents", items: selectedItems())
    }

    @objc private func copyToDownloads(_ sender: Any?) {
        send("copy-downloads", items: selectedItems())
    }

    @objc private func copyToChosenDirectory(_ sender: Any?) {
        send("copy-choose", items: selectedItems())
    }

    // MARK: - Finder 与剪切板

    @objc private func toggleHiddenFiles(_ sender: Any?) {
        send("toggle-hidden")
    }

    @objc private func cutItems(_ sender: Any?) {
        send("cut", items: selectedItems())
    }

    @objc private func pasteItems(_ sender: Any?) {
        send("paste", target: targetDirectory())
    }

    // MARK: - 菜单构造

    private func newFileMenu() -> NSMenu {
        let menu = NSMenu(title: "新建文件")
        menu.addItem(item("文本文档（.txt）", #selector(newTextFile(_:))))
        menu.addItem(item("Word 文档（.docx）", #selector(newWordFile(_:))))
        menu.addItem(item("Excel 工作表（.xlsx）", #selector(newExcelFile(_:))))
        return menu
    }

    private func copyInfoMenu() -> NSMenu {
        let menu = NSMenu(title: "复制")
        menu.addItem(item("复制完整路径", #selector(copyPaths(_:))))
        menu.addItem(item("复制文件名", #selector(copyNames(_:))))
        return menu
    }

    private func openWithMenu() -> NSMenu {
        let menu = NSMenu(title: "使用应用打开")
        menu.addItem(item("Visual Studio Code", #selector(openInVSCode(_:))))
        menu.addItem(item("Trae", #selector(openInTrae(_:))))
        menu.addItem(item("IntelliJ IDEA", #selector(openInIDEA(_:))))
        return menu
    }

    private enum TransferMenuOperation {
        case move
        case copy
    }

    private func transferMenu(operation: TransferMenuOperation) -> NSMenu {
        let menu = NSMenu(title: operation == .move ? "快速移动到" : "快速复制到")

        switch operation {
        case .move:
            menu.addItem(item("桌面", #selector(moveToDesktop(_:))))
            menu.addItem(item("文稿", #selector(moveToDocuments(_:))))
            menu.addItem(item("下载", #selector(moveToDownloads(_:))))
            menu.addItem(item("选择目录…", #selector(moveToChosenDirectory(_:))))
        case .copy:
            menu.addItem(item("桌面", #selector(copyToDesktop(_:))))
            menu.addItem(item("文稿", #selector(copyToDocuments(_:))))
            menu.addItem(item("下载", #selector(copyToDownloads(_:))))
            menu.addItem(item("选择目录…", #selector(copyToChosenDirectory(_:))))
        }

        return menu
    }

    private func item(_ title: String, _ selector: Selector) -> NSMenuItem {
        let menuItem = NSMenuItem(title: title, action: selector, keyEquivalent: "")
        menuItem.target = self
        return menuItem
    }

    private func submenuItem(
        title: String,
        menu: NSMenu,
        enabled: Bool = true
    ) -> NSMenuItem {
        let menuItem = NSMenuItem(title: title, action: nil, keyEquivalent: "")
        menuItem.submenu = menu
        menuItem.isEnabled = enabled
        return menuItem
    }

    // MARK: - Finder 上下文

    private func selectedItems() -> [URL] {
        finderController.selectedItemURLs() ?? []
    }

    private func selectedOrTargetedItems() -> [URL] {
        let selected = selectedItems()
        if !selected.isEmpty {
            return selected
        }
        return finderController.targetedURL().map { [$0] } ?? []
    }

    private func targetDirectory() -> URL? {
        let selected = selectedItems()
        if selected.count == 1, isDirectory(selected[0]) {
            return selected[0]
        }

        if let targeted = finderController.targetedURL() {
            return isDirectory(targeted)
                ? targeted
                : targeted.deletingLastPathComponent()
        }

        return selected.first?.deletingLastPathComponent()
    }

    private func isDirectory(_ url: URL) -> Bool {
        var isDirectory: ObjCBool = false
        return FileManager.default.fileExists(
            atPath: url.path,
            isDirectory: &isDirectory
        ) && isDirectory.boolValue
    }

    private func writeToPasteboard(_ text: String) {
        guard !text.isEmpty else {
            return
        }
        let pasteboard = NSPasteboard.general
        pasteboard.clearContents()
        pasteboard.setString(text, forType: .string)
    }

    private func send(
        _ action: String,
        items: [URL] = [],
        target: URL? = nil
    ) {
        guard let url = ActionURLBuilder.make(
            action: action,
            items: items,
            target: target
        ) else {
            return
        }
        NSWorkspace.shared.open(url)
    }
}
