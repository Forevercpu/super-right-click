import AppKit

/// 接收 Finder“服务”菜单传入的文件 URL，并交给现有动作路由执行。
@MainActor
final class ServiceProvider: NSObject {
    static let shared = ServiceProvider()

    private override init() {}

    @objc(performService:userData:error:)
    func performService(
        _ pasteboard: NSPasteboard,
        userData: String,
        error: AutoreleasingUnsafeMutablePointer<NSString?>
    ) {
        let items = readFileURLs(from: pasteboard)
        let target = targetDirectory(for: items)

        ActionRouter.shared.handle(
            action: userData,
            items: items,
            target: target
        )
    }

    private func readFileURLs(from pasteboard: NSPasteboard) -> [URL] {
        let options: [NSPasteboard.ReadingOptionKey: Any] = [
            .urlReadingFileURLsOnly: true
        ]

        return pasteboard
            .readObjects(forClasses: [NSURL.self], options: options)?
            .compactMap { object in
                guard let url = object as? NSURL, url.isFileURL else {
                    return nil
                }
                return url as URL
            } ?? []
    }

    /// 选中文件夹时以文件夹本身为目标；选中文件时以它所在的目录为目标。
    private func targetDirectory(for items: [URL]) -> URL? {
        guard let first = items.first else {
            return nil
        }

        var isDirectory: ObjCBool = false
        if items.count == 1,
           FileManager.default.fileExists(
               atPath: first.path,
               isDirectory: &isDirectory
           ),
           isDirectory.boolValue {
            return first
        }

        return first.deletingLastPathComponent()
    }
}
