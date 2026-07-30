import AppKit

enum ServiceManager {
    /// 让 Launch Services 重新扫描应用 Info.plist 中声明的 NSServices。
    static func refresh() {
        NSUpdateDynamicServices()
    }
}
