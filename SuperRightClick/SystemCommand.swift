import Foundation

enum SystemCommand {
    struct Result {
        let status: Int32
        let output: String
    }

    static func run(_ executable: String, arguments: [String]) throws -> Result {
        let process = Process()
        let pipe = Pipe()

        process.executableURL = URL(fileURLWithPath: executable)
        process.arguments = arguments
        process.standardOutput = pipe
        process.standardError = pipe

        try process.run()
        process.waitUntilExit()

        let data = pipe.fileHandleForReading.readDataToEndOfFile()
        let output = String(data: data, encoding: .utf8) ?? ""
        return Result(status: process.terminationStatus, output: output)
    }
}

