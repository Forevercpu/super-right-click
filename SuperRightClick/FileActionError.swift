import Foundation

enum FileActionError: LocalizedError {
    case missingTarget
    case noSelectedItems
    case applicationNotFound(String)
    case terminalNotFound
    case couldNotCreateFile(String)
    case officePackageFailed
    case noCutItems
    case commandFailed(String)

    var errorDescription: String? {
        switch self {
        case .missingTarget:
            "没有取得当前 Finder 目录，请重新打开 Finder 后再试。"
        case .noSelectedItems:
            "请先在 Finder 中选择文件或文件夹。"
        case .applicationNotFound(let name):
            "没有找到 \(name)，请确认它已安装在“应用程序”目录中。"
        case .terminalNotFound:
            "没有找到 macOS 自带的终端应用。"
        case .couldNotCreateFile(let name):
            "无法创建“\(name)”，请检查当前目录的写入权限。"
        case .officePackageFailed:
            "Office 文件模板生成失败。"
        case .noCutItems:
            "剪切板里没有等待粘贴的文件。"
        case .commandFailed(let command):
            "系统命令执行失败：\(command)"
        }
    }
}

