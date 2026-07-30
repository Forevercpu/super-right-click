import Foundation

struct ActionRequest {
    let action: String
    let items: [URL]
    let target: URL?

    init?(url: URL) {
        guard url.scheme == "superrightclick",
              url.host == "action",
              let components = URLComponents(url: url, resolvingAgainstBaseURL: false) else {
            return nil
        }

        let action = url.path.trimmingCharacters(in: CharacterSet(charactersIn: "/"))
        guard !action.isEmpty else {
            return nil
        }

        self.action = action
        self.items = components.queryItems?
            .filter { $0.name == "item" }
            .compactMap(\.value)
            .map { URL(fileURLWithPath: $0) } ?? []

        self.target = components.queryItems?
            .first { $0.name == "target" }?
            .value
            .map { URL(fileURLWithPath: $0) }
    }
}

