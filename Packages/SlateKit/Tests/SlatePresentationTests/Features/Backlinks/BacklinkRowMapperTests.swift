import Foundation
import SlateDomain
import Testing
@testable import SlatePresentation

@MainActor
@Suite struct BacklinkRowMapperTests {
    @Test func aRowShowsTitleFolderAndContext() {
        let note = NoteSummary(id: NoteID(rawValue: "a"), path: VaultPath(rawValue: "MyApp/ABC-1 Fix/Notes.md"), title: "Notes", updated: .distantPast, preview: "")

        let model = BacklinkRowMapper.model(for: Backlink(note: note, context: "see [[Plan]]"))

        #expect(model == BacklinkRowModel(id: NoteID(rawValue: "a"), title: "Notes", folder: "MyApp / ABC-1 Fix", context: "see [[Plan]]"))
    }

    @Test func rowsKeepTheOrderOfTheBacklinks() {
        let first = NoteSummary(id: NoteID(rawValue: "b"), path: VaultPath(rawValue: "B.md"), title: "B", updated: .distantPast, preview: "")
        let second = NoteSummary(id: NoteID(rawValue: "a"), path: VaultPath(rawValue: "Work/A.md"), title: "A", updated: .distantPast, preview: "")

        let models = BacklinkRowMapper.models(for: [Backlink(note: first, context: ""), Backlink(note: second, context: "x")])

        #expect(models.map(\.id) == [NoteID(rawValue: "b"), NoteID(rawValue: "a")])
        #expect(models.map(\.folder) == ["", "Work"])
    }

    @Test func thePopoverHasOneTitleAndAnEmptyLine() {
        #expect(BacklinkRowMapper.title == "Links here")
        #expect(BacklinkRowMapper.emptyTitle == "No notes link here.")
    }

    @Test func theHintCountsNotes() {
        #expect(BacklinkRowMapper.hint(count: 1) == "1 note links here")
        #expect(BacklinkRowMapper.hint(count: 3) == "3 notes link here")
    }
}
