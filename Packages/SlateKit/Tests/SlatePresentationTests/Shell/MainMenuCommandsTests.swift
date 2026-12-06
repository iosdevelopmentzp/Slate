import AppKit
import SlateDomain
import SlateTestSupport
import Testing
@testable import SlatePresentation

@MainActor
@Suite struct MainMenuCommandsTests {
    private let harness = StoreHarness()
    private let target = MenuTarget()

    private var commands: MainMenuCommands {
        MainMenuCommands(
            noteList: harness.noteList,
            search: harness.search,
            layout: harness.layout,
            vault: harness.vault,
            files: harness.files,
            editor: harness.editor,
            navigator: harness.navigator,
            settings: harness.settings
        )
    }

    private func menu() -> NSMenu {
        MainMenuBuilder(app: [], file: [], note: commands.note(), go: commands.go(), view: commands.view(), appearance: commands.appearance(), target: target).build()
    }

    private func submenu(_ title: String, in menu: NSMenu) throws -> NSMenu {
        try #require(menu.item(withTitle: title)?.submenu)
    }

    private func validated(_ menu: NSMenu) -> [NSMenuItem] {
        menu.items.forEach { _ = target.validateMenuItem($0) }
        return menu.items.filter { $0.isSeparatorItem == false }
    }

    @Test func theNoteMenuAndTheCardMenuComeFromTheOneList() throws {
        let note = try submenu("Note", in: menu())

        #expect(note.items.filter { $0.isSeparatorItem == false }.map(\.title) == MenuNoteCommand.noteMenu.map { $0.title(isPinned: false) })
        #expect(MenuNoteCommand.cardMenu.allSatisfy(MenuNoteCommand.noteMenu.contains))
        #expect(note.items.map(\.title) == [
            "Pin", "Move to", "Duplicate", "",
            "Show in Finder", "Copy Path", "Copy Link", "",
            "Versions", "Find in Note", "",
            "Export as PDF", "Export as HTML", "",
            "Move to Trash",
        ])
    }

    @Test func noteCommandsWaitForASelectedNote() throws {
        let note = try submenu("Note", in: menu())

        let enabled = validated(note).map { target.validateMenuItem($0) }

        #expect(enabled == Array(repeating: false, count: 10) + [true])
    }

    @Test func pinSaysWhatItWillDo() async throws {
        harness.seed("Notes/A.md", id: "a", title: "A", pinned: true)
        try await harness.index()
        await harness.noteList.refresh()
        harness.noteList.select(NoteID(rawValue: "a"))
        let note = try submenu("Note", in: menu())

        #expect(validated(note).first?.title == "Unpin")
    }

    @Test func moveToListsTheOtherFoldersWhenItOpens() async throws {
        await harness.vault.refresh()
        harness.seed("Notes/A.md", id: "a", title: "A")
        try await harness.index()
        await harness.noteList.refresh()
        harness.noteList.select(NoteID(rawValue: "a"))
        let main = menu()
        let move = try submenu("Move to", in: try submenu("Note", in: main))

        #expect(move.delegate != nil)
        #expect(move.items.isEmpty)
        move.delegate?.menuNeedsUpdate?(move)

        let titles = move.items.map(\.title)
        #expect(titles.contains("Inbox"))
        #expect(titles.contains("Notes") == false)
    }

    @Test func moveToSaysSoWhenNoNoteIsSelected() throws {
        let main = menu()
        let move = try submenu("Move to", in: try submenu("Note", in: main))

        #expect(move.delegate != nil)
        move.delegate?.menuNeedsUpdate?(move)

        #expect(move.items.map(\.title) == [MenuTarget.emptyTitle])
        #expect(move.items.first?.isEnabled == false)
    }

    @Test func viewItemsSayTheState() throws {
        harness.layout.showsSidebar = true
        harness.layout.showsList = true
        let view = try submenu("View", in: menu())

        #expect(validated(view).map(\.title).prefix(3) == ["Hide Folders", "Hide Notes List", "Full Width"])

        harness.layout.showsSidebar = false
        harness.layout.showsList = false
        #expect(validated(view).map(\.title).prefix(3) == ["Show Folders", "Show Notes List", "Full Width"])
        #expect(view.items.contains { $0.title.contains("or Hide") } == false)
    }

    @Test func fullWidthIsTicked() throws {
        let view = try submenu("View", in: menu())
        let full = try #require(view.item(withTitle: "Full Width"))

        _ = target.validateMenuItem(full)

        #expect(full.state == (harness.editor.isWide ? .on : .off))
    }

    @Test func goListsTheFirstNineFolders() async throws {
        await harness.vault.refresh()
        let go = try submenu("Go", in: menu())

        let folders = go.items.filter { $0.keyEquivalentModifierMask == [.command] && Int($0.keyEquivalent) != nil }

        #expect(folders.map(\.title) == harness.vault.spaces.prefix(9).map(\.folder.rawValue))
        #expect(MainMenuCommands.goFolders(harness.vault.spaces) == harness.vault.spaces.prefix(9).map(\.folder))
    }
}
