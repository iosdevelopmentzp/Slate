import Foundation
import SlateDomain
import Testing
@testable import SlatePresentation

@MainActor
@Suite struct ListKeyMoveTests {
    private let folder = FolderPath(rawValue: "Work/Meetings")
    private let file = VaultPath(rawValue: "Work/budget.csv")

    @Test func rowsGoFoldersThenTheNotesOfEveryGroupThenFiles() {
        let rows = ListKeyMove.rows(folders: [folder], sections: sections, files: [file])

        #expect(rows == [.folder(folder), .note(id("a")), .note(id("b")), .note(id("c")), .file(file)])
    }

    @Test func downAndUpCrossTheGroups() {
        let rows = ListKeyMove.rows(folders: [folder], sections: sections, files: [file])

        #expect(ListKeyMove.target(from: .note(id("b")), in: rows, by: 1) == .note(id("c")))
        #expect(ListKeyMove.target(from: .note(id("c")), in: rows, by: 1) == .file(file))
        #expect(ListKeyMove.target(from: .note(id("a")), in: rows, by: -1) == .folder(folder))
    }

    @Test func theEndsStop() {
        let rows = ListKeyMove.rows(folders: [folder], sections: sections, files: [file])

        #expect(ListKeyMove.target(from: .file(file), in: rows, by: 1) == nil)
        #expect(ListKeyMove.target(from: .folder(folder), in: rows, by: -1) == nil)
    }

    @Test func withNothingSelectedDownTakesTheFirstAndUpTheLast() {
        let rows = ListKeyMove.rows(folders: [folder], sections: sections, files: [file])

        #expect(ListKeyMove.target(from: nil, in: rows, by: 1) == .folder(folder))
        #expect(ListKeyMove.target(from: nil, in: rows, by: -1) == .file(file))
        #expect(ListKeyMove.target(from: .note(id("elsewhere")), in: rows, by: 1) == .folder(folder))
    }

    @Test func anEmptyListHasNoTarget() {
        #expect(ListKeyMove.target(from: nil, in: [], by: 1) == nil)
    }

    private var sections: [NoteListSection] {
        [
            NoteListSection(id: .pinned, notes: [summary("a")]),
            NoteListSection(id: .today, notes: [summary("b"), summary("c")]),
        ]
    }

    private func id(_ raw: String) -> NoteID {
        NoteID(rawValue: raw)
    }

    private func summary(_ raw: String) -> NoteSummary {
        NoteSummary(id: id(raw), path: VaultPath(rawValue: "Work/\(raw).md"), title: raw, pinned: false, created: nil, updated: Date(timeIntervalSince1970: 0), preview: "")
    }
}
