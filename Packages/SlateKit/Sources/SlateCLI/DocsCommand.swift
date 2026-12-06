import ArgumentParser
import Foundation
import SlateDomain

struct DocsCommand: ParsableCommand {
    static let configuration = CommandConfiguration(commandName: "docs", abstract: "The guide to Slate: the list of topics, or one topic.")

    @Argument(help: "The topic, like keys or folders. Without it: the list of topics.") var topic: String?
    @Flag(name: .long, help: "Print JSON.") var json = false

    func run() throws {
        print(try Self.output(topic: topic, json: json), terminator: "")
    }

    static func output(topic name: String?, json: Bool) throws -> String {
        guard let name else {
            return json ? encoded(["topics": SlateGuide.topics.map(summary)]) : SlateGuide.index
        }
        let topic = try SlateGuide.topic(name)
        guard json else { return topic.page }
        var object = summary(topic)
        object["text"] = topic.text
        return encoded(object)
    }

    private static func summary(_ topic: SlateGuide.Topic) -> [String: String] {
        ["id": topic.id, "title": topic.title, "summary": topic.summary]
    }

    private static func encoded(_ object: Any) -> String {
        let data = (try? JSONSerialization.data(withJSONObject: object, options: [.prettyPrinted, .sortedKeys, .withoutEscapingSlashes])) ?? Data()
        return String(decoding: data, as: UTF8.self) + "\n"
    }
}
