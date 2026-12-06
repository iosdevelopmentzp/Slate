import CoreGraphics
import SlateUI
import Testing
@testable import SlatePresentation

@MainActor
@Suite struct FormatBarFoldTests {
    @Test func aWideBarShowsEveryGroup() {
        #expect(FormatBarFold.fold(width: 720) == .none)
        #expect(FormatBarFold.fold(width: FormatBarFold.none.requiredWidth) == .none)
    }

    @Test func groupsFoldFromTheEnd() {
        #expect(FormatBarFold.fold(width: FormatBarFold.none.requiredWidth - 1) == .more)
        #expect(FormatBarFold.fold(width: FormatBarFold.more.requiredWidth - 1) == .inserts)
        #expect(FormatBarFold.fold(width: FormatBarFold.inserts.requiredWidth - 1) == .lists)
        #expect(FormatBarFold.fold(width: FormatBarFold.lists.requiredWidth - 1) == .text)
        #expect(FormatBarFold.fold(width: 0) == .text)
    }

    @Test func eachFoldNeedsLessRoomThanTheOneBefore() {
        let widths = FormatBarFold.allCases.map(\.requiredWidth)

        #expect(widths == widths.sorted(by: >))
    }

    @Test func thePageOfTheNarrowestWindowKeepsTheTextAndListButtons() {
        let page = WindowLayout.minimumSize.width - WindowLayout.defaultListWidth
        let fold = FormatBarFold.fold(width: page - TokenSpacing.xxl * 2)

        #expect(fold == .inserts)
        #expect(fold.showsText)
        #expect(fold.showsLists)
    }

    @Test func theNoteTextWidthShowsEveryGroup() {
        #expect(FormatBarFold.fold(width: TokenLayout.textWidth) == .none)
    }

    @Test func onlyAFoldedBarHasTheMenu() {
        #expect(FormatBarFold.none.hasMenu == false)
        #expect(FormatBarFold.allCases.filter(\.hasMenu) == [.more, .inserts, .lists, .text])
    }

    @Test func theWidthCountsButtonsGapsAndTheStyleMenu() {
        let button = TokenLayout.controlRegular
        let inGroup = TokenSpacing.xs
        let between = TokenSpacing.l

        #expect(FormatBarFold.text.requiredWidth == FormatBarFold.styleMenuWidth + between + button)
        #expect(FormatBarFold.lists.requiredWidth == FormatBarFold.styleMenuWidth + between + button * 5 + inGroup * 4)
    }
}
