import Foundation

struct CutStore {
    private struct Payload: Codable {
        let paths: [String]
    }

    private let fileManager = FileManager.default

    func save(_ urls: [URL]) throws {
        let payload = Payload(paths: urls.map(\.path))
        let data = try JSONEncoder().encode(payload)
        try fileManager.createDirectory(
            at: storageURL.deletingLastPathComponent(),
            withIntermediateDirectories: true
        )
        try data.write(to: storageURL, options: .atomic)
    }

    func load() throws -> [URL] {
        guard fileManager.fileExists(atPath: storageURL.path) else {
            return []
        }
        let data = try Data(contentsOf: storageURL)
        let payload = try JSONDecoder().decode(Payload.self, from: data)
        return payload.paths.map { URL(fileURLWithPath: $0) }
    }

    func clear() {
        try? fileManager.removeItem(at: storageURL)
    }

    private var storageURL: URL {
        let applicationSupport = try? fileManager.url(
            for: .applicationSupportDirectory,
            in: .userDomainMask,
            appropriateFor: nil,
            create: true
        )
        let root = applicationSupport ?? fileManager.homeDirectoryForCurrentUser
        return root
            .appendingPathComponent("SuperRightClick", isDirectory: true)
            .appendingPathComponent("cut-items.json", isDirectory: false)
    }
}

