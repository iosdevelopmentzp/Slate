import Foundation
import GRDB
import SlateDomain
import SlateTestSupport
import Testing
@testable import SlateData

@Suite struct GRDBSearchIndexTests {
    private let index: GRDBSearchIndex
    private let builder = IndexedNoteBuilder()

    init() throws {
        index = try GRDBSearchIndex(writer: DatabaseQueue())
    }

    private func note(_ path: String, id: String, title: String? = nil, type: String? = nil, ticket: String? = nil, pinned: Bool = false, tags: [String]? = nil, status: String? = nil, updated: TimeInterval = 1_000, body: String) -> IndexedNote {
        let vaultPath = VaultPath(rawValue: path)
        let header = NoteHeader(id: NoteID(rawValue: id), title: title ?? vaultPath.stem, type: type, updated: Date(timeIntervalSince1970: updated), tags: tags, pinned: pinned, ticket: ticket, status: status)
        let meta = FileMeta(path: vaultPath, created: Date(timeIntervalSince1970: 1), modified: Date(timeIntervalSince1970: updated), size: body.utf8.count)
        return builder.build(NoteDocument(path: vaultPath, header: header, body: body, hash: ContentHash(rawValue: id), meta: meta))
    }

    private func search(_ text: String, limit: Int = 20) async throws -> [String] {
        try await index.search(SearchQueryParser.parse(text, now: Date(timeIntervalSince1970: 2_000), timeZone: .gmt), limit: limit).map(\.summary.title)
    }

    @Test func upsertThenSummaries() async throws {
        try await index.upsert(note("Tasks/A.md", id: "a", ticket: "ABC-1", tags: ["ios"], body: "Hello #audio\n- [ ] one\n- [x] two"))

        let summary = try #require(try await index.summaries(space: nil).first)
        #expect(summary.title == "A")
        #expect(summary.ticket == "ABC-1")
        #expect(summary.tags == ["audio", "ios"])
        #expect(summary.openTodos == 1)
        #expect(try await index.summaries(space: SpaceName(rawValue: "Notes")).isEmpty)
        #expect(try await index.summary(id: NoteID(rawValue: "a"))?.path == VaultPath(rawValue: "Tasks/A.md"))
    }

    @Test func upsertReplacesTheOldRow() async throws {
        try await index.upsert(note("Notes/A.md", id: "a", body: "first words"))
        try await index.upsert(note("Notes/A.md", id: "a", body: "second words"))

        #expect(try await search("first").isEmpty)
        #expect(try await search("second") == ["A"])
        #expect(try await index.summaries(space: nil).count == 1)
    }

    @Test func aDuplicateIDGetsAPathID() async throws {
        try await index.upsert(note("Notes/A.md", id: "same", body: "a"))
        try await index.upsert(note("Notes/B.md", id: "same", body: "b"))

        let ids = Set(try await index.summaries(space: nil).map(\.id.rawValue))
        #expect(ids == ["same", "path:Notes/B.md"])
    }

    @Test func removeDeletesEverything() async throws {
        try await index.upsert(note("Notes/A.md", id: "a", tags: ["x"], body: "words [[B]]"))

        try await index.remove(path: VaultPath(rawValue: "Notes/A.md"))

        #expect(try await index.summaries(space: nil).isEmpty)
        #expect(try await search("words").isEmpty)
        #expect(try await index.tags().isEmpty)
        #expect(try await index.notesLinking(to: "B").isEmpty)
    }

    @Test func fileStatesRoundTrip() async throws {
        try await index.upsert(note("Notes/A.md", id: "a", updated: 1_234.5, body: "x"))

        let state = try #require(try await index.fileStates()[VaultPath(rawValue: "Notes/A.md")])
        #expect(state.matches(FileMeta(path: VaultPath(rawValue: "Notes/A.md"), created: .distantPast, modified: Date(timeIntervalSince1970: 1_234.5), size: 1)))

        try await index.updateState(IndexedFileState(modified: Date(timeIntervalSince1970: 9), size: 7, hash: ContentHash(rawValue: "h")), for: VaultPath(rawValue: "Notes/A.md"))
        #expect(try await index.fileStates()[VaultPath(rawValue: "Notes/A.md")]?.size == 7)
    }

    @Test func searchFindsWordsByPrefixAndRanksTitlesFirst() async throws {
        try await index.upsert(note("Notes/A.md", id: "a", title: "Engine notes", body: "the retain cycle is in the audio engine"))
        try await index.upsert(note("Notes/B.md", id: "b", title: "Retain cycle", body: "fixed in the engine delegate"))
        try await index.upsert(note("Notes/C.md", id: "c", title: "Other", body: "nothing here"))

        #expect(try await search("retain engine") == ["Retain cycle", "Engine notes"])
        #expect(try await search("reta") == ["Retain cycle", "Engine notes"])
    }

    @Test func anyPartOfTheTextIsFound() async throws {
        try await index.upsert(note("Notes/A.md", id: "a", body: "| [BACK-7929](https://example.atlassian.net/browse/BACK-7929) | To Do |"))
        try await index.upsert(note("Notes/B.md", id: "b", body: "set account_deletion_period in the settings"))
        try await index.upsert(note("Notes/C.md", id: "c", body: "nothing here"))

        #expect(try await search("7929") == ["A"])
        #expect(try await search("792") == ["A"])
        #expect(try await search("ACK-79") == ["A"])
        #expect(try await search("eletio") == ["B"])
        #expect(try await search("account_deletion") == ["B"])
        #expect(try await search("BACK eletio").isEmpty)
    }

    @Test func aTextShorterThanThreeCharactersIsFoundToo() async throws {
        try await index.upsert(note("Notes/A.md", id: "a", body: "Relates: BACK-7929"))
        try await index.upsert(note("Notes/B.md", id: "b", body: "100% done here"))
        try await index.upsert(note("Notes/C.md", id: "c", body: "nothing"))

        #expect(try await search("29") == ["A"])
        #expect(try await search("0%") == ["B"])
        #expect(try await search("e_").isEmpty)
        #expect(try await search("-29").sorted() == ["B", "C"])
        #expect(try await index.search(SearchQuery(terms: ["29"]), limit: 5).first?.excerpt.contains("BACK-7929") == true)
    }

    @Test func aPartOfAFileTextIsFound() async throws {
        try await index.upsert(files: [file("Work/report.txt", "Ticket BACK-7929 is open"), file("Work/other.txt", "nothing")])

        #expect(try await searchFiles("792") == ["Work/report.txt"])
        #expect(try await searchFiles("29") == ["Work/report.txt"])
        #expect(try await searchFiles("t -29") == ["Work/other.txt"])
        #expect(try await searchFiles("zz").isEmpty)
    }

    @Test func excerptShowsTheMatchingText() async throws {
        try await index.upsert(note("Notes/A.md", id: "a", body: String(repeating: "filler ", count: 40) + "the retain cycle " + String(repeating: "more ", count: 40)))

        let hit = try #require(try await index.search(SearchQuery(terms: ["retain"]), limit: 5).first)
        #expect(hit.excerpt.contains("retain"))
        #expect(hit.excerpt.contains("…"))
    }

    @Test func excerptOfAnIndexHitHasNoMarks() async throws {
        let body = "## Context\nThe **retain** cycle in [[Engine|the engine]], see [log](https://example.com/log)\n\n| a | b |"
        try await index.upsert(note("Notes/A.md", id: "a", body: body))

        let hit = try #require(try await index.search(SearchQuery(terms: ["retain"]), limit: 5).first)
        #expect(hit.excerpt == "Context · The retain cycle in the engine, see log · a b")
    }

    @Test func aWordNextToAMarkIsFound() async throws {
        try await index.upsert(note("Notes/A.md", id: "a", body: "**retain**cycle and ==audio== engine\n> [!NOTE] Watch out"))

        #expect(try await search(#""audio engine""#) == ["A"])
        #expect(try await search("retaincycle") == ["A"])
        #expect(try await search("NOTE").isEmpty)
        #expect(try await search("Watch") == ["A"])
    }

    @Test func excerptOfANoteFoundByItsTitleIsTheStartOfItsText() async throws {
        try await index.upsert(note("Notes/A.md", id: "a", title: "Retain cycle", body: "# Steps\nOpen the **profile** screen"))

        let hit = try #require(try await index.search(SearchQuery(terms: ["retain"]), limit: 5).first)
        #expect(hit.excerpt == "Steps · Open the profile screen")
    }

    @Test func aFileExcerptIsOneLine() async throws {
        try await index.upsert(files: [file("Work/report.txt", "Release\nchecklist is open")])

        let hit = try #require(try await index.searchFiles(SearchQuery(terms: ["checklist"]), limit: 5).first)
        #expect(hit.excerpt == "Release · checklist is open")
    }

    @Test func phrasesAndExclusions() async throws {
        try await index.upsert(note("Notes/A.md", id: "a", body: "audio engine delegate"))
        try await index.upsert(note("Notes/B.md", id: "b", body: "engine audio draft"))

        #expect(try await search(#""audio engine""#) == ["A"])
        #expect(try await search("audio -draft") == ["A"])
        #expect(try await search("-draft") == ["A"])
    }

    @Test func filters() async throws {
        try await index.upsert(note("Tasks/T1.md", id: "t1", type: "task", ticket: "ABC-2324", tags: ["audio/engine"], status: "active", body: "- [ ] fix\n```swift\nx\n```"))
        try await index.upsert(note("Tasks/T2.md", id: "t2", type: "task", status: "done", body: "![](../_attachments/a.png)"))
        try await index.upsert(note("Notes/N.md", id: "n", pinned: true, updated: 1_500, body: "plain https://example.com"))

        #expect(try await search("type:task status:active") == ["T1"])
        #expect(try await search("tag:audio") == ["T1"])
        #expect(try await search("ticket:abc-2324") == ["T1"])
        #expect(try await search("is:todo") == ["T1"])
        #expect(try await search("has:code") == ["T1"])
        #expect(try await search("has:image") == ["T2"])
        #expect(try await search("has:link") == ["N"])
        #expect(try await search("is:pinned") == ["N"])
        #expect(try await search("space:tasks -status:done") == ["T1"])
        #expect(try await search("after:1970-01-01").first == "N")
        #expect(try await search("-has:tag").count == 2)
    }

    @Test func hostileInputNeverThrows() async throws {
        try await index.upsert(note("Notes/A.md", id: "a", body: "x"))

        for text in [#"""#, #"a "b"#, "'", "(", ")", ":", "-", "a:b", "AND OR NOT", "*", "NEAR(", #"\"#, "^x"] {
            _ = try await search(text)
        }
    }

    @Test func lookupsByStemTicketAndLinks() async throws {
        try await index.upsert(note("Notes/Plan.md", id: "p", ticket: "ABC-9", body: "x"))
        try await index.upsert(note("Notes/Ref.md", id: "r", body: "see [[plan]] and [[Notes/Plan#x]]"))

        #expect(try await index.notes(named: "PLAN").map(\.id.rawValue) == ["p"])
        #expect(try await index.notes(withTicket: "abc-9").map(\.id.rawValue) == ["p"])
        #expect(try await index.notesLinking(to: "Plan").map(\.id.rawValue) == ["r"])
    }

    @Test func markdownLinksToANoteCountAsLinks() async throws {
        try await index.upsert(note("Notes/Plan.md", id: "p", body: "x"))
        try await index.upsert(note("Notes/Ref.md", id: "r", body: "read [the plan](Plan.md)"))
        try await index.upsert(note("Notes/Web.md", id: "w", body: "[site](https://example.com/Plan.md)"))

        #expect(try await index.notesLinking(to: "plan").map(\.id.rawValue) == ["r"])
    }

    @Test func tagsAndTodos() async throws {
        try await index.upsert(note("Notes/A.md", id: "a", tags: ["b"], body: "#a\n- [ ] one\n- [x] two"))
        try await index.upsert(note("Notes/B.md", id: "b", body: "#a"))

        #expect(try await index.tags() == [TagCount(tag: "a", count: 2), TagCount(tag: "b", count: 1)])
        #expect(try await index.todos(isDone: false) == [TodoItem(noteID: NoteID(rawValue: "a"), line: 1, text: "one", isDone: false)])
    }

    @Test func resetEmptiesTheIndex() async throws {
        try await index.upsert(note("Notes/A.md", id: "a", body: "x"))

        try await index.reset()

        #expect(try await index.summaries(space: nil).isEmpty)
    }

    @Test func openRebuildsAFileFromAnotherVault() async throws {
        let folder = try TemporaryDirectory()
        let url = folder.url.appendingPathComponent("support/index.sqlite")
        let first = try GRDBSearchIndex.open(at: url, vaultPath: "/a")
        try await first.upsert(note("Notes/A.md", id: "a", body: "x"))

        let same = try GRDBSearchIndex.open(at: url, vaultPath: "/a")
        #expect(try await same.summaries(space: nil).count == 1)
        let other = try GRDBSearchIndex.open(at: url, vaultPath: "/b")
        #expect(try await other.summaries(space: nil).isEmpty)
    }

    @Test func openRebuildsAFileFromAnOlderVersion() async throws {
        let folder = try TemporaryDirectory()
        let url = folder.url.appendingPathComponent("support/index.sqlite")
        let first = try GRDBSearchIndex.open(at: url, vaultPath: "/a")
        try await first.upsert(note("Notes/A.md", id: "a", body: "x"))
        try await first.writer.write { db in
            try db.execute(sql: "UPDATE meta SET value = ? WHERE key = 'schema_version'", arguments: [String(IndexSchema.version - 1)])
        }

        let reopened = try GRDBSearchIndex.open(at: url, vaultPath: "/a")

        #expect(try await reopened.summaries(space: nil).isEmpty)
    }

    private func file(_ path: String, _ text: String, size: Int = 1) -> IndexedFile {
        IndexedFile(path: VaultPath(rawValue: path), stamp: FileStamp(modified: Date(timeIntervalSince1970: 5), size: size), text: text)
    }

    private func searchFiles(_ text: String) async throws -> [String] {
        try await index.searchFiles(SearchQueryParser.parse(text, now: Date(timeIntervalSince1970: 2_000), timeZone: .gmt), limit: 20).map(\.path.rawValue)
    }

    @Test func filesAreFoundByTextAndByName() async throws {
        try await index.upsert(files: [
            file("Work/crash.log", "Fatal error in the player"),
            file("Work/App.swift", "let engine = Engine()"),
            file("Home/shot.png", ""),
        ])

        #expect(try await searchFiles("fatal") == ["Work/crash.log"])
        #expect(try await searchFiles("shot") == ["Home/shot.png"])
        #expect(try await searchFiles("eng") == ["Work/App.swift"])
        #expect(try await searchFiles("player -fatal").isEmpty)
        #expect(try await searchFiles("tag:ios fatal").isEmpty)
        #expect(try await index.searchFiles(SearchQuery(terms: ["fatal"]), limit: 5).first?.excerpt.contains("Fatal") == true)
        #expect(try await search("fatal").isEmpty)
    }

    @Test func fileSearchKeepsToTheFolder() async throws {
        try await index.upsert(files: [file("Work/a.txt", "milk"), file("Home/b.txt", "milk")])

        #expect(try await searchFiles("milk space:Home") == ["Home/b.txt"])
    }

    @Test func fileUpsertReplacesAndRemoveDeletes() async throws {
        try await index.upsert(files: [file("Work/a.txt", "first")])
        try await index.upsert(files: [file("Work/a.txt", "second", size: 7)])

        #expect(try await searchFiles("first").isEmpty)
        #expect(try await searchFiles("second") == ["Work/a.txt"])
        #expect(try await index.fileStamps()[VaultPath(rawValue: "Work/a.txt")]?.size == 7)

        try await index.removeFile(path: VaultPath(rawValue: "Work/a.txt"))
        #expect(try await searchFiles("second").isEmpty)
        #expect(try await index.fileStamps().isEmpty)
    }

    @Test func resetClearsTheFilesToo() async throws {
        try await index.upsert(files: [file("Work/a.txt", "first")])

        try await index.reset()

        #expect(try await index.fileStamps().isEmpty)
    }
}
