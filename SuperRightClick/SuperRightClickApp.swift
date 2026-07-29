import SwiftUI

@main
struct SuperRightClickApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) private var appDelegate

    var body: some Scene {
        MenuBarExtra("SuperRightClick", systemImage: "cursorarrow.click.2") {
            SettingsLink {
                Label("设置与安装说明", systemImage: "gearshape")
            }

            Divider()

            Button("重新启用 Finder 扩展") {
                ExtensionManager.enableAndRestartFinder()
            }

            Divider()

            Button("退出超级右键") {
                NSApplication.shared.terminate(nil)
            }
        }

        Settings {
            SettingsView()
        }
    }
}
