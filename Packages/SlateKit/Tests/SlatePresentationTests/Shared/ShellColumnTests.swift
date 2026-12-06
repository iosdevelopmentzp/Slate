import Testing
@testable import SlatePresentation

@MainActor
@Suite struct ShellColumnTests {
    private let all: [ShellColumn] = [.sidebar, .list, .title, .text]

    @Test func tabWalksSidebarListTitleText() {
        #expect(ShellColumn.next(after: .sidebar, forward: true, in: all) == .list)
        #expect(ShellColumn.next(after: .list, forward: true, in: all) == .title)
        #expect(ShellColumn.next(after: .title, forward: true, in: all) == .text)
    }

    @Test func shiftTabWalksBack() {
        #expect(ShellColumn.next(after: .text, forward: false, in: all) == .title)
        #expect(ShellColumn.next(after: .title, forward: false, in: all) == .list)
        #expect(ShellColumn.next(after: .list, forward: false, in: all) == .sidebar)
    }

    @Test func theWalkStopsAtBothEnds() {
        #expect(ShellColumn.next(after: .text, forward: true, in: all) == nil)
        #expect(ShellColumn.next(after: .sidebar, forward: false, in: all) == nil)
    }

    @Test func aHiddenColumnIsSkipped() {
        let visible = ShellColumn.visible(showsSidebar: true, showsList: false, hasPage: true)

        #expect(visible == [.sidebar, .title, .text])
        #expect(ShellColumn.next(after: .sidebar, forward: true, in: visible) == .title)
        #expect(ShellColumn.next(after: .title, forward: false, in: visible) == .sidebar)
    }

    @Test func aFocusInAHiddenColumnMovesToItsNeighbour() {
        let visible = ShellColumn.visible(showsSidebar: false, showsList: true, hasPage: true)

        #expect(ShellColumn.next(after: .sidebar, forward: true, in: visible) == .list)
        #expect(ShellColumn.next(after: .sidebar, forward: false, in: visible) == nil)
    }

    @Test func withoutAPageTheWalkEndsInTheList() {
        let visible = ShellColumn.visible(showsSidebar: true, showsList: true, hasPage: false)

        #expect(visible == [.sidebar, .list])
        #expect(ShellColumn.next(after: .list, forward: true, in: visible) == nil)
    }

    @Test func fromNowhereTabStartsAtTheFirstColumnAndShiftTabAtTheLast() {
        #expect(ShellColumn.next(after: nil, forward: true, in: all) == .sidebar)
        #expect(ShellColumn.next(after: nil, forward: false, in: all) == .text)
    }
}
