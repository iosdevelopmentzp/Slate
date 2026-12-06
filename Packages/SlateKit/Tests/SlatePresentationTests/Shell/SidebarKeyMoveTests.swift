import SlateDomain
import SlateUI
import Testing
@testable import SlatePresentation

@MainActor
@Suite struct SidebarKeyMoveTests {
    private let work = FolderPath(rawValue: "Work")
    private let meetings = FolderPath(rawValue: "Work/Meetings")
    private let weekly = FolderPath(rawValue: "Work/Meetings/Weekly")
    private let ideas = FolderPath(rawValue: "Ideas")
    private let app = FolderPath(rawValue: "MyApp")

    private var items: [SidebarKeyItem] {
        SidebarKeyMove.items(
            folderRows: [row(work, .expanded), row(meetings, .collapsed), row(ideas, .empty)],
            projectRows: [row(app, .collapsed)]
        )
    }

    @Test func theVisibleTreeRunsFromAllNotesToTheTrash() {
        #expect(items.map(\.source) == [.all, .space(work.space), .folder(meetings), .space(ideas.space), .space(app.space), .trash])
    }

    @Test func downAndUpMoveThroughTheVisibleTree() {
        #expect(SidebarKeyMove.target(from: .all, in: items, by: 1) == .space(work.space))
        #expect(SidebarKeyMove.target(from: .folder(meetings), in: items, by: 1) == .space(ideas.space))
        #expect(SidebarKeyMove.target(from: .space(app.space), in: items, by: 1) == .trash)
        #expect(SidebarKeyMove.target(from: .space(ideas.space), in: items, by: -1) == .folder(meetings))
    }

    @Test func theEndsStop() {
        #expect(SidebarKeyMove.target(from: .all, in: items, by: -1) == nil)
        #expect(SidebarKeyMove.target(from: .trash, in: items, by: 1) == nil)
    }

    @Test func aFolderOutOfTheTreeStartsAtAnEnd() {
        #expect(SidebarKeyMove.target(from: .folder(weekly), in: items, by: 1) == .all)
        #expect(SidebarKeyMove.target(from: .folder(weekly), in: items, by: -1) == .trash)
    }

    @Test func rightOpensAClosedFolder() {
        #expect(SidebarKeyMove.right(from: .folder(meetings), in: items) == .expand(meetings))
        #expect(SidebarKeyMove.right(from: .space(work.space), in: items) == nil)
        #expect(SidebarKeyMove.right(from: .space(ideas.space), in: items) == nil)
        #expect(SidebarKeyMove.right(from: .all, in: items) == nil)
    }

    @Test func leftClosesAnOpenFolder() {
        #expect(SidebarKeyMove.left(from: .space(work.space), in: items) == .collapse(work))
    }

    @Test func leftOnAClosedFolderGoesToItsParent() {
        #expect(SidebarKeyMove.left(from: .folder(meetings), in: items) == .show(.space(work.space)))
    }

    @Test func leftOnATopFolderOrAllNotesDoesNothing() {
        #expect(SidebarKeyMove.left(from: .space(ideas.space), in: items) == nil)
        #expect(SidebarKeyMove.left(from: .all, in: items) == nil)
        #expect(SidebarKeyMove.left(from: .trash, in: items) == nil)
    }

    private func row(_ id: FolderPath, _ disclosure: FolderDisclosure) -> FolderTreeRow {
        FolderTreeRow(id: id, title: id.name, icon: "folder", tint: .blue, level: id.depth - 1, disclosure: disclosure, isProject: false, repository: nil, canDelete: true, deleteTarget: "Notes")
    }
}
