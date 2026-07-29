import AppKit
import SwiftUI

struct SettingsView: View {
    @State private var extensionStatus = ExtensionManager.registrationStatus()

    private let featureRows = [
        ("doc.badge.plus", "新建文件", "TXT、Word、Excel"),
        ("doc.on.doc", "复制信息", "完整路径、文件名"),
        ("terminal", "快速打开", "终端、VS Code、Trae、IDEA"),
        ("folder", "文件操作", "移动、复制、剪切、粘贴"),
        ("eye", "隐藏文件", "切换 Finder 隐藏文件显示")
    ]

    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            HStack(spacing: 14) {
                Image(systemName: "cursorarrow.click.2")
                    .font(.system(size: 34, weight: .medium))
                    .foregroundStyle(.tint)

                VStack(alignment: .leading, spacing: 3) {
                    Text("SuperRightClick")
                        .font(.title2.bold())
                    Text("为 Finder 补充高频右键操作")
                        .foregroundStyle(.secondary)
                }
            }

            Divider()

            VStack(alignment: .leading, spacing: 12) {
                Text("首次安装")
                    .font(.headline)

                Text("点击下方按钮注册并启用扩展，然后重启 Finder。如果菜单仍未出现，请前往“系统设置 → 通用 → 登录项与扩展 → Finder”手动开启“SuperRightClick”。")
                    .fixedSize(horizontal: false, vertical: true)
                    .foregroundStyle(.secondary)

                HStack {
                    Button("注册、启用并重启 Finder") {
                        ExtensionManager.enableAndRestartFinder()
                        extensionStatus = ExtensionManager.registrationStatus()
                    }
                    .buttonStyle(.borderedProminent)

                    Button("打开扩展设置") {
                        ExtensionManager.openSystemSettings()
                    }
                }

                HStack(spacing: 6) {
                    Text("扩展状态：")
                        .foregroundStyle(.secondary)
                    Text(extensionStatus)
                        .fontWeight(.medium)
                    Button {
                        extensionStatus = ExtensionManager.registrationStatus()
                    } label: {
                        Image(systemName: "arrow.clockwise")
                    }
                    .buttonStyle(.plain)
                    .help("刷新扩展状态")
                }
                .font(.callout)
            }

            Divider()

            VStack(alignment: .leading, spacing: 10) {
                Text("第一版功能")
                    .font(.headline)

                ForEach(featureRows, id: \.1) { icon, title, detail in
                    HStack(spacing: 10) {
                        Image(systemName: icon)
                            .frame(width: 22)
                            .foregroundStyle(.tint)
                        Text(title)
                            .frame(width: 76, alignment: .leading)
                        Text(detail)
                            .foregroundStyle(.secondary)
                    }
                }
            }

            Spacer(minLength: 0)

            Text("适配 Apple Silicon · macOS 26 / 27")
                .font(.caption)
                .foregroundStyle(.tertiary)
        }
        .padding(24)
        .frame(width: 500, height: 540)
    }
}
