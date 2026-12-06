import SlateDomain
import Testing
@testable import SlatePresentation

@MainActor
@Suite struct ShellFocusTests {
    @Test func aKeyMoveShowsTheRing() {
        let focus = ShellFocus()
        focus.focusByKeys(.sidebar)

        #expect(focus.isActive(.sidebar))
        #expect(focus.ringsRows(in: .sidebar))
        #expect(focus.ringsRows(in: .list) == false)
    }

    @Test func aClickMakesTheColumnActiveWithoutARing() {
        let focus = ShellFocus()
        focus.focusByKeys(.sidebar)
        focus.focusByPointer(.list)

        #expect(focus.isActive(.list))
        #expect(focus.isActive(.sidebar) == false)
        #expect(focus.ringsRows(in: .list) == false)
    }

    @Test func aClickInAColumnWithRowsTakesTheKeysFromTheText() {
        let focus = ShellFocus()
        var taken = 0
        focus.takeKeys = { taken += 1 }
        focus.focusByPointer(.list)
        focus.focusByPointer(.title)

        #expect(taken == 1)
    }

    @Test func typingInTheTextMakesNoColumnOfRowsActive() {
        let focus = ShellFocus()
        focus.focusByKeys(.list)
        focus.textInputChanged(to: .text)

        #expect(focus.isActive(.list) == false)
        #expect(focus.ringsRows(in: .list) == false)
    }

    @Test func aFieldInTheListKeepsTheListActiveWithoutARing() {
        let focus = ShellFocus()
        focus.focusByKeys(.list)
        focus.textInputChanged(to: .list)

        #expect(focus.isActive(.list))
        #expect(focus.ringsRows(in: .list) == false)
    }

    @Test func leavingTheTextForNoInputClearsTheColumn() {
        let focus = ShellFocus()
        focus.textInputChanged(to: .text)
        focus.textInputChanged(to: nil)

        #expect(focus.column == nil)
    }

    @Test func leavingAFieldKeepsTheColumnOfRows() {
        let focus = ShellFocus()
        focus.focusByKeys(.sidebar)
        focus.textInputChanged(to: nil)

        #expect(focus.isActive(.sidebar))
    }

    @Test func theWindowStartsInTheListOrTheSidebar() {
        let focus = ShellFocus()
        focus.start(in: [.sidebar, .list, .title, .text])
        #expect(focus.isActive(.list))

        let noList = ShellFocus()
        noList.start(in: [.sidebar, .title, .text])
        #expect(noList.isActive(.sidebar))
        #expect(noList.showsRing == false)
    }

    @Test func aStartDoesNotOverrideAColumn() {
        let focus = ShellFocus()
        focus.focusByKeys(.sidebar)
        focus.start(in: [.sidebar, .list])

        #expect(focus.isActive(.sidebar))
    }

    @Test func aSubfolderRowStaysOnTheKeysAndANoteDoesNot() {
        let focus = ShellFocus()
        let folder = ListKeyRow.folder(FolderPath(rawValue: "Work/Meetings"))
        focus.moveInList(to: folder)
        #expect(focus.listRow == folder)
        #expect(focus.ringsRows(in: .list))

        focus.moveInList(to: .note(NoteID(rawValue: "a")))
        #expect(focus.listRow == nil)
    }

    @Test func everyKeyMoveAsksToShowItsRow() {
        let focus = ShellFocus()
        let note = ListKeyRow.note(NoteID(rawValue: "a"))
        focus.moveInList(to: note)
        let first = focus.reveal
        focus.moveInList(to: note)

        #expect(first?.target == .row(note))
        #expect(focus.reveal != first)
        focus.moveInSidebar(to: .all)
        #expect(focus.reveal?.target == .source(.all))
        #expect(focus.isActive(.sidebar))
    }

    @Test func aClickInTheListDropsTheSubfolderRow() {
        let focus = ShellFocus()
        focus.moveInList(to: .folder(FolderPath(rawValue: "Work/Meetings")))
        focus.focusByPointer(.list)

        #expect(focus.listRow == nil)
    }

    @Test func aSecondChangeToTheSameStateKeepsTheColumn() {
        let focus = ShellFocus()
        focus.focusByKeys(.list)
        focus.focusByKeys(.list)

        #expect(focus.column == .list)
        #expect(focus.showsRing)
    }
}
