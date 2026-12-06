import Foundation
import SlateDomain
import Testing

@Suite struct SlateGuideTests {
    private static let parkedScreenNames = [
        "Insert Template", "Float on Top", "Saved Searches", "Open TODOs", "Command Palette",
        "Copy as Markdown", "Note Window", "Tag Chips", "Daily Notes",
    ]

    @Test func everyTopicHasAnIdATitleASummaryAndText() {
        for topic in SlateGuide.topics {
            #expect(topic.id.isEmpty == false)
            #expect(topic.title.isEmpty == false, "\(topic.id)")
            #expect(topic.summary.hasSuffix("."), "\(topic.id)")
            #expect(topic.text.count > 200, "\(topic.id)")
        }
    }

    @Test func theTopicsAreTheSeventeenOfThePlan() {
        #expect(SlateGuide.topics.map(\.id) == [
            "start", "folders", "look", "notes", "editor", "search", "keys", "quick-note", "files",
            "projects", "versions", "agents", "cli", "format", "settings", "updates", "limits",
        ])
        #expect(Set(SlateGuide.topics.map(\.id)).count == SlateGuide.topics.count)
    }

    @Test func aTopicIsFoundByItsIdInAnyCase() throws {
        #expect(try SlateGuide.topic(" Keys ").id == "keys")
        #expect(try SlateGuide.topic("quick-note").page.hasPrefix("# Quick note"))
    }

    @Test func anUnknownTopicNamesTheTopicsThatExist() {
        #expect(throws: GuideError.unknownTopic("colours")) {
            try SlateGuide.topic("colours")
        }
        let message = GuideError.unknownTopic("colours").localizedDescription
        #expect(message.contains("colours"))
        #expect(SlateGuide.topics.allSatisfy { message.contains($0.id) })
    }

    @Test func theIndexListsEveryTopic() {
        for topic in SlateGuide.topics {
            #expect(SlateGuide.index.contains("- `\(topic.id)`: \(topic.title). \(topic.summary)"))
        }
    }

    @Test func everyReferenceToATopicNamesATopicThatExists() throws {
        let ids = Set(SlateGuide.topics.map(\.id))
        let pattern = try NSRegularExpression(pattern: "topic `([a-z-]+)`")
        for topic in SlateGuide.topics {
            let text = topic.text as NSString
            for match in pattern.matches(in: topic.text, range: NSRange(location: 0, length: text.length)) {
                let reference = text.substring(with: match.range(at: 1))
                #expect(ids.contains(reference), "\(topic.id) names the topic \(reference)")
            }
        }
    }

    @Test func lookNamesEveryColour() throws {
        let look = try SlateGuide.topic("look").text
        for color in SpaceColor.allCases {
            #expect(look.contains("`\(color.rawValue)`"), "\(color.rawValue)")
        }
    }

    @Test func lookNamesEveryIconByNameAndSymbol() throws {
        let look = try SlateGuide.topic("look").text
        for icon in SpaceIcon.allCases {
            #expect(look.localizedCaseInsensitiveContains("| \(icon.name) | `\(icon.symbol)`"), "\(icon.name)")
        }
    }

    @Test func formatNamesEveryKnownHeaderKey() throws {
        let format = try SlateGuide.topic("format").text
        for key in NoteHeader.knownKeys {
            #expect(format.contains("| `\(key)` |"), "\(key)")
        }
    }

    @Test func noTopicNamesAParkedFeature() {
        for topic in SlateGuide.topics {
            for name in Self.parkedScreenNames {
                #expect(topic.page.localizedCaseInsensitiveContains(name) == false, "\(topic.id) names \(name)")
            }
        }
    }
}
