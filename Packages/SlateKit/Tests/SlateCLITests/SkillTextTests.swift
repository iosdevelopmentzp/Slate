import Foundation
import SlateDomain
import Testing
@testable import SlateCLI

@Suite struct SkillTextTests {
    private static let skillFile = CommandText.repository.appendingPathComponent("Skills/slate/SKILL.md")

    private let text: String

    init() throws {
        text = try String(contentsOf: Self.skillFile, encoding: .utf8)
    }

    private var frontmatter: [(key: String, value: String)] {
        guard text.hasPrefix("---\n") else { return [] }
        let rest = text.dropFirst(4)
        guard let end = rest.range(of: "\n---\n") else { return [] }
        return rest[..<end.lowerBound].split(separator: "\n").compactMap { line in
            guard let colon = line.firstIndex(of: ":") else { return nil }
            let key = String(line[..<colon])
            let value = line[line.index(after: colon)...].trimmingCharacters(in: .whitespaces)
            return (key, value)
        }
    }

    @Test func theFrontmatterHasOnlyANameAndADescription() {
        #expect(frontmatter.map(\.key) == ["name", "description"])
        #expect(frontmatter.first?.value == "slate")
        #expect(Self.skillFile.deletingLastPathComponent().lastPathComponent == "slate")
    }

    @Test func theDescriptionFitsTheLimit() throws {
        let description = try #require(frontmatter.last?.value)

        #expect(description.isEmpty == false)
        #expect(description.count <= 1024, "\(description.count)")
    }

    @Test func theSkillStaysShort() {
        #expect(text.split(separator: "\n", omittingEmptySubsequences: false).count <= 130)
    }

    @Test func everyCommandInTheSkillParses() {
        #expect(CommandText.commands(in: text).count > 20)
        #expect(CommandText.failures(in: text).isEmpty, "\(CommandText.failures(in: text))")
    }

    @Test func everyTopicTheSkillNamesExists() {
        let topics = CommandText.topics(in: text)

        #expect(topics.isEmpty == false)
        for topic in topics {
            #expect(throws: Never.self, "\(topic)") {
                _ = try SlateGuide.topic(topic)
            }
        }
    }

    @Test func aCommandThatDoesNotExistIsAFailure() {
        let text = "Run `slate folder remove Work`, `slate note move \"Groceries\"`, `slate folder delete` and `slate docs keys`."

        #expect(CommandText.failures(in: text) == ["slate folder remove Work", "slate note move \"Groceries\""])
    }

    @Test func theWordsSplitAtSpacesOutsideQuotes() {
        #expect(CommandText.words(#"slate note rename "Groceries" "Shopping list""#) == ["slate", "note", "rename", "Groceries", "Shopping list"])
        #expect(CommandText.words(#"slate new "" --json"#) == ["slate", "new", "", "--json"])
    }
}
