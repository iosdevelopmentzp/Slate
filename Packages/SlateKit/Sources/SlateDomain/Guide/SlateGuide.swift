import Foundation

package enum SlateGuide {
    package struct Topic: Hashable, Sendable {
        package let id: String
        package let title: String
        package let summary: String
        package let text: String

        package init(id: String, title: String, summary: String, text: String) {
            self.id = id
            self.title = title
            self.summary = summary
            self.text = text
        }

        package var page: String {
            "# \(title)\n\n\(text.trimmingCharacters(in: .whitespacesAndNewlines))\n"
        }
    }

    package static let topics: [Topic] = [
        start, folders, look, notes, editor, search, keys, quickNote, files,
        projects, versions, agents, cli, format, settings, updates, limits,
    ]

    package static func topic(_ name: String) throws -> Topic {
        let wanted = name.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        guard let topic = topics.first(where: { $0.id == wanted }) else { throw GuideError.unknownTopic(name) }
        return topic
    }

    package static var index: String {
        let lines = topics.map { "- `\($0.id)`: \($0.title). \($0.summary)" }
        return """
        # The Slate guide

        This guide describes the Slate that is installed on this Mac. Read a topic with `slate docs <topic>`.

        \(lines.joined(separator: "\n"))

        """
    }
}
