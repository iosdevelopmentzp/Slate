import Foundation
import SlateDomain
import Testing
@testable import SlatePresentation

@MainActor
@Suite struct SearchResultMapperTests {
    private let calendar: Calendar = {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "UTC") ?? .gmt
        return calendar
    }()

    private var now: Date {
        calendar.date(from: DateComponents(year: 2026, month: 12, day: 6, hour: 15)) ?? .distantPast
    }

    private func hit(_ path: String, title: String? = nil, excerpt: String = "") -> SearchHit {
        let vaultPath = VaultPath(rawValue: path)
        let summary = NoteSummary(id: NoteID(rawValue: path), path: vaultPath, title: title ?? vaultPath.stem, pinned: false, created: nil, updated: now, preview: "")
        return SearchHit(summary: summary, excerpt: excerpt, rank: 0)
    }

    private func set(_ notes: [SearchHit], files: [FileHit] = [], notesLimited: Bool = false, filesLimited: Bool = false) -> SearchResultSet {
        SearchResultMapper.resultSet(notes: notes, files: files, words: ["login"], notesLimited: notesLimited, filesLimited: filesLimited, now: now, calendar: calendar)
    }

    @Test func notesAreGroupedByFolderInTheOrderOfTheirBestHit() {
        let hits = [
            hit("Work/Meetings/a.md"),
            hit("Notes/b.md"),
            hit("Work/Meetings/c.md"),
            hit("d.md"),
        ]

        let result = set(hits)

        #expect(result.groups.map(\.id) == ["Work/Meetings", "Notes", ""])
        #expect(result.groups.map(\.title) == ["Work › Meetings", "Notes", "Notes folder"])
        #expect(result.groups.map { $0.rows.map(\.id.rawValue) } == [["Work/Meetings/a.md", "Work/Meetings/c.md"], ["Notes/b.md"], ["d.md"]])
        #expect(SearchResultMapper.grouped(hits).map(\.id.rawValue) == ["Work/Meetings/a.md", "Work/Meetings/c.md", "Notes/b.md", "d.md"])
    }

    @Test func filesComeLastInTheWalkOrder() {
        let file = FileHit(path: VaultPath(rawValue: "Work/login.png"), excerpt: "", rank: 0)

        let result = set([hit("Notes/b.md")], files: [file])

        #expect(result.order == [.note(NoteID(rawValue: "Notes/b.md")), .file(file.path)])
        #expect(result.files.first?.name == "login.png")
        #expect(result.files.first?.isImage == true)
        #expect(result.countText == "2 results")
    }

    @Test func aTitleMatchMarksTheWordInTheTitle() throws {
        let model = try #require(set([hit("Notes/x.md", title: "Login flow", excerpt: "The flow of the screen.")]).groups.first?.rows.first)

        #expect(model.title == "Login flow")
        #expect(model.words == ["login"])
        #expect(SearchResultMapper.marks(in: model.title, words: model.words) == [NSRange(location: 0, length: 5)])
        #expect(SearchResultMapper.marks(in: model.excerpt, words: model.words).isEmpty)
    }

    @Test func aLimitedSetSaysSoInTheLastRow() {
        #expect(set([hit("Notes/b.md")]).limitText == nil)
        #expect(set([hit("Notes/b.md")], notesLimited: true).limitText == "First 1 note shown")
        #expect(SearchResultMapper.limitText(notes: 100, files: nil) == "First 100 notes shown")
        #expect(SearchResultMapper.limitText(notes: nil, files: 100) == "First 100 files shown")
        #expect(SearchResultMapper.limitText(notes: 100, files: 100) == "First 100 notes and 100 files shown")
    }

    @Test func aFileHitShowsItsNameAndText() {
        let hit = FileHit(path: VaultPath(rawValue: "MyApp/Task/crash.log"), excerpt: "Fatal error", rank: 0)

        let model = SearchResultMapper.model(for: hit, words: ["fatal"])

        #expect(model.id == hit.path)
        #expect(model.name == "crash.log")
        #expect(model.excerpt == "Fatal error")
        #expect(model.isImage == false)
    }

    @Test func equalHitsGiveEqualSets() {
        let hits = [hit("Notes/b.md"), hit("Work/a.md")]

        #expect(set(hits) == set(hits))
    }
}
