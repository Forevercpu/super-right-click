import AppKit
import SwiftUI

struct SettingsView: View {
    @State private var didRefreshServices = false
    @State private var serviceRefreshSucceeded = false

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
                Text("右键服务")
                    .font(.headline)

                Text("把 App 放入“应用程序”并启动一次。随后在 Finder 中选中文件或文件夹，右键打开“服务”，即可看到以“SuperRightClick ·”开头的操作。")
                    .fixedSize(horizontal: false, vertical: true)
                    .foregroundStyle(.secondary)

                Button("刷新右键服务") {
                    serviceRefreshSucceeded = ServiceManager.refresh(force: true)
                    didRefreshServices = true
                }
                    .buttonStyle(.borderedProminent)

                if didRefreshServices {
                    Label(
                        serviceRefreshSucceeded
                            ? "已强制登记 App，请在 Finder“服务”中验证"
                            : "系统登记命令未成功，请确认 App 位于“应用程序”",
                        systemImage: serviceRefreshSucceeded
                            ? "checkmark.circle.fill"
                            : "exclamationmark.triangle.fill"
                    )
                        .foregroundStyle(serviceRefreshSucceeded ? .green : .orange)
                        .font(.callout)
                }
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
        .frame(width: 500, height: 520)
    }
}
