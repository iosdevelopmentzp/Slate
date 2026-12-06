import Testing
@testable import SlatePresentation

@Suite struct MenuNoteCommandTests {
    @Test func theCardMenuIsPartOfTheNoteMenuInTheSameOrder() {
        #expect(MenuNoteCommand.noteMenu.filter(MenuNoteCommand.cardMenu.contains) == MenuNoteCommand.cardMenu)
        #expect(MenuNoteCommand.cardMenu.map { $0.title(isPinned: false) } == ["Pin", "Move to", "Duplicate", "Show in Finder", "Copy Path", "Copy Link", "Move to Trash"])
    }

    @Test func pinSaysWhatItWillDo() {
        #expect(MenuNoteCommand.pin.title(isPinned: false) == "Pin")
        #expect(MenuNoteCommand.pin.title(isPinned: true) == "Unpin")
        #expect(MenuNoteCommand.pin.systemImage(isPinned: true) == "pin.slash")
    }

    @Test func iconsFollowTheIconTable() {
        #expect(MenuNoteCommand.versions.systemImage(isPinned: false) == "clock.arrow.circlepath")
        #expect(MenuNoteCommand.findInNote.systemImage(isPinned: false) == "text.magnifyingglass")
        #expect(MenuNoteCommand.showInFinder.systemImage(isPinned: false) == "arrow.up.forward.square")
        #expect(MenuNoteCommand.moveTo.systemImage(isPinned: false) == "folder")
    }
}
