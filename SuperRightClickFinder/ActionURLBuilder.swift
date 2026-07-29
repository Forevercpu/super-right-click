import Foundation

enum ActionURLBuilder {
    static func make(
        action: String,
        items: [URL] = [],
        target: URL? = nil
    ) -> URL? {
        var components = URLComponents()
        components.scheme = "superrightclick"
        components.host = "action"
        components.path = "/\(action)"

        var queryItems = items.map {
            URLQueryItem(name: "item", value: $0.path)
        }
        if let target {
            queryItems.append(URLQueryItem(name: "target", value: target.path))
        }
        components.queryItems = queryItems.isEmpty ? nil : queryItems

        return components.url
    }
}

