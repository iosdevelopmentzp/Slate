import CoreGraphics
import Testing
@testable import SlatePresentation

@MainActor
@Suite struct EditorToolbarFormTests {
    @Test func aWidePageShowsBothGroups() {
        #expect(EditorToolbarForm.form(pageWidth: 740) == .full)
        #expect(EditorToolbarForm.form(pageWidth: EditorToolbarForm.fullWidth) == .full)
    }

    @Test func aNarrowPageFoldsTheNoteGroupIntoOneMenu() {
        #expect(EditorToolbarForm.form(pageWidth: EditorToolbarForm.fullWidth - 1) == .compact)
        #expect(EditorToolbarForm.form(pageWidth: EditorToolbarForm.compactWidth) == .compact)
    }

    @Test func aVeryNarrowPageFoldsEverythingIntoOneMenu() {
        #expect(EditorToolbarForm.form(pageWidth: EditorToolbarForm.compactWidth - 1) == .minimal)
        #expect(EditorToolbarForm.form(pageWidth: 180) == .minimal)
    }

    @Test func thePageOfTheNarrowestWindowWithTheListShowsBothGroups() {
        #expect(EditorToolbarForm.form(pageWidth: WindowLayout.minimumSize.width - WindowLayout.defaultListWidth) == .full)
    }

    @Test func thePathKeepsItsRoomInEveryForm() {
        #expect(EditorToolbarForm.fullWidth > EditorToolbarForm.compactWidth)
        #expect(EditorToolbarForm.compactWidth > EditorToolbarForm.minimumPathWidth)
    }
}
