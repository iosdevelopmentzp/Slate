import Foundation
import SlateDomain
import SlateUI
import Testing
@testable import SlatePresentation

@MainActor
@Suite struct EditorMetaLineMapperTests {
    private let now = Date(timeIntervalSince1970: 1_800_000_000)

    @Test func aTaskNoteShowsItsFactsInOrder() {
        let task = TaskLineModel(status: .active, statusTag: TagModel("In progress", tint: .blue), ticket: "ABC-123", branch: "feature/ABC-123")

        let items = EditorMetaLineMapper.items(task: task, linkCount: 3, modified: now, headerLines: 2, now: now)

        #expect(items.map(\.id) == ["status", "ticket", "branch", "links", "edited", "headerLines"])
        #expect(items[0] == .status(.active, TagModel("In progress", tint: .blue)))
        #expect(items[1] == .ticket("ABC-123"))
        #expect(items[2] == .branch("feature/ABC-123"))
        #expect(items[3] == .links("3 links here"))
        #expect(items[5] == .headerLines("2 extra header lines"))
    }

    @Test func aPlainNoteShowsOnlyTheEditDate() {
        let items = EditorMetaLineMapper.items(task: nil, linkCount: 0, modified: now, headerLines: 0, now: now)

        #expect(items == [.edited("Edited \(ListDate.text(now, now: now, calendar: .current))")])
    }

    @Test func aTaskWithoutTicketOrBranchShowsOnlyItsStatus() {
        let task = TaskLineModel(status: .todo, statusTag: TagModel("To do", tint: .gray), ticket: nil, branch: nil)

        let items = EditorMetaLineMapper.items(task: task, linkCount: 0, modified: now, headerLines: 0, now: now)

        #expect(items.map(\.id) == ["status", "edited"])
    }

    @Test func oneLinkAndOneLineAreSingular() {
        let items = EditorMetaLineMapper.items(task: nil, linkCount: 1, modified: now, headerLines: 1, now: now)

        #expect(items.contains(.links("1 link here")))
        #expect(items.contains(.headerLines("1 extra header line")))
    }

    @Test func theSameNoteGivesTheSameLine() {
        let first = EditorMetaLineMapper.items(task: nil, linkCount: 2, modified: now, headerLines: 0, now: now)
        let second = EditorMetaLineMapper.items(task: nil, linkCount: 2, modified: now, headerLines: 0, now: now.addingTimeInterval(1))

        #expect(first == second)
    }
}
