import Foundation

struct JSONRPCLine: Sendable {
    let text: String
    let method: String?
    let id: String?

    init(_ text: String) {
        self.text = text
        let object = (try? JSONSerialization.jsonObject(with: Data(text.utf8))) as? [String: Any]
        method = object?["method"] as? String
        id = object?["id"].flatMap(Self.fragment)
    }

    var isRequest: Bool {
        method != nil && id != nil
    }

    var isResponse: Bool {
        method == nil && id != nil
    }

    static func error(id: String, message: String) -> String {
        let text = fragment(message) ?? "\"\""
        return "{\"jsonrpc\":\"2.0\",\"id\":\(id),\"error\":{\"code\":-32603,\"message\":\(text)}}"
    }

    private static func fragment(_ value: Any) -> String? {
        guard value is String || value is NSNumber,
              let data = try? JSONSerialization.data(withJSONObject: value, options: [.fragmentsAllowed, .withoutEscapingSlashes])
        else { return nil }
        return String(decoding: data, as: UTF8.self)
    }
}
