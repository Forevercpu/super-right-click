# SuperRightClick

面向 Apple Silicon Mac 的 Finder 右键菜单增强工具，当前目标系统为 macOS 26，并通过 Xcode 27 预览环境持续检查 macOS 27 兼容性。

## 第一版功能

- 新建 TXT、Word、Excel 文件
- 复制完整路径、复制文件名
- 在当前目录打开终端
- 使用 Visual Studio Code、Trae、IntelliJ IDEA 打开
- 快速移动或复制到桌面、文稿、下载或手动选择的目录
- 切换 Finder 隐藏文件显示
- 剪切与粘贴文件

## 获取安装包

每次提交都会由 GitHub Actions 在 macOS 26 + Apple Silicon 环境构建。可在 Actions 页面下载 `SuperRightClick-AppleSilicon` 构建产物；正式版本会发布到 Releases。

安装步骤见 [INSTALL.md](INSTALL.md)。

## 系统要求

- Apple Silicon Mac
- macOS 15 或更高版本
- 重点适配 macOS 26 / 27
