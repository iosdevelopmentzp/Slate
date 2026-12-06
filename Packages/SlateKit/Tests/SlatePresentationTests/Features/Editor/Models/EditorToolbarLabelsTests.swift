import Testing
@testable import SlatePresentation

@MainActor
@Suite struct EditorToolbarLabelsTests {
    @Test func theLinksButtonCountsTheNotes() {
        #expect(EditorToolbarLabels.links(count: 0) == "Links here")
        #expect(EditorToolbarLabels.links(count: 1) == "1 note links here")
        #expect(EditorToolbarLabels.links(count: 4) == "4 notes link here")
    }

    @Test func hintsNameTheShortcut() {
        #expect(EditorToolbarLabels.findInNote == "Find in Note (⌥⌘F)")
        #expect(EditorToolbarLabels.headings == "Headings (⇧⌘O)")
        #expect(EditorToolbarLabels.fullWidth == "Full Width (⇧⌘0)")
    }

    @Test func fullWidthChangesItsIcon() {
        #expect(EditorToolbarLabels.fullWidthIcon(isWide: false) == "arrow.left.and.right")
        #expect(EditorToolbarLabels.fullWidthIcon(isWide: true) == "arrow.right.and.line.vertical.and.arrow.left")
    }
}
