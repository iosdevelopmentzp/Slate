import ArgumentParser
import Foundation
import MCP
import SlateDomain
import Testing
@testable import SlateCLI

@Suite struct DocsCommandTests {
    private func object(_ text: String) throws -> [String: Any] {
        try #require(try JSONSerialization.jsonObject(with: Data(text.utf8)) as? [String: Any])
    }

    private static func commandPaths(_ command: any ParsableCommand.Type, prefix: String) -> [String] {
        let configuration = command.configuration
        guard configuration.shouldDisplay else { return [] }
        let path = "\(prefix) \(command._commandName)"
        return [path] + configuration.subcommands.flatMap { commandPaths($0, prefix: path) }
    }

    @Test func withoutATopicItListsEveryTopic() throws {
        let index = try DocsCommand.output(topic: nil, json: false)

        #expect(SlateGuide.topics.allSatisfy { index.contains("`\($0.id)`") })
    }

    @Test func aTopicPrintsItsPage() throws {
        let page = try DocsCommand.output(topic: "keys", json: false)

        #expect(page.hasPrefix("# Keys\n"))
        #expect(page.contains("`⇧⌘N`"))
    }

    @Test func anUnknownTopicNamesTheTopicsThatExist() {
        #expect(throws: GuideError.unknownTopic("colors")) {
            try DocsCommand.output(topic: "colors", json: false)
        }
    }

    @Test func jsonGivesTheTopicsAndOneTopic() throws {
        let index = try object(try DocsCommand.output(topic: nil, json: true))
        let topics = try #require(index["topics"] as? [[String: String]])
        #expect(topics.map { $0["id"] } == SlateGuide.topics.map(\.id))
        #expect(topics.allSatisfy { $0["title"] != nil && $0["summary"] != nil })

        let look = try object(try DocsCommand.output(topic: "look", json: true))
        #expect(look["id"] as? String == "look")
        #expect((look["text"] as? String)?.contains("`teal`") == true)
    }

    @Test func theCommandParsesATopic() throws {
        let command = try #require(try SlateCommand.parseAsRoot(["docs", "folders", "--json"]) as? DocsCommand)

        #expect(command.topic == "folders")
        #expect(command.json)
    }

    @Test func theTopicCLINamesEveryCommand() throws {
        let cli = try SlateGuide.topic("cli").text
        let paths = SlateCommand.configuration.subcommands.flatMap { Self.commandPaths($0, prefix: "slate") }

        #expect(paths.count > 10)
        for path in paths {
            #expect(cli.contains("`\(path)"), "\(path)")
        }
    }

    @Test func theTopicAgentsNamesEveryTool() throws {
        let agents = try SlateGuide.topic("agents").text

        for tool in MCPToolCatalog.tools {
            #expect(agents.contains("`\(tool.name)`"), "\(tool.name)")
        }
    }
}
