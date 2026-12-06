import AppKit
import Testing
@testable import SlateEditor

@MainActor
@Suite struct RichTextControllerScrollEdgeTests {
    private let harness = EditorHarness(markdown: (1...300).map { "Paragraph number \($0)." }.joined(separator: "\n\n"))

    private var origin: CGFloat {
        harness.controller.scrollView.contentView.bounds.minY
    }

    @Test func aTopInsetKeepsTheFirstLineBelowIt() {
        harness.controller.apply(topInset: 120)

        #expect(origin == -120)
        #expect(harness.controller.scrollOffset == 0)
    }

    @Test func aChangedInsetAtTheTopStaysAtTheTop() {
        harness.controller.apply(topInset: 120)

        harness.controller.apply(topInset: 150)

        #expect(origin == -150)
        #expect(harness.controller.scrollOffset == 0)
    }

    @Test func aChangedInsetInTheMiddleKeepsTheLineUnderTheHeader() {
        harness.controller.apply(topInset: 120)
        let clip = harness.controller.scrollView.contentView
        clip.scroll(to: NSPoint(x: 0, y: 900))
        harness.controller.scrollView.reflectScrolledClipView(clip)

        harness.controller.apply(topInset: 150)

        #expect(harness.controller.scrollOffset == 1_020)
    }

    private func location(of needle: String) -> Int {
        (harness.text as NSString).range(of: needle).location
    }

    private func top(of location: Int) throws -> CGFloat {
        let layout = try #require(harness.textView.textLayoutManager)
        let start = try #require(layout.location(layout.documentRange.location, offsetBy: location))
        layout.ensureLayout(for: NSTextRange(location: start))
        let fragment = try #require(layout.textLayoutFragment(for: start))
        return fragment.layoutFragmentFrame.minY + harness.textView.textContainerOrigin.y
    }

    @Test func aRestoredLineSitsJustUnderTheInset() throws {
        harness.controller.apply(topInset: 120)
        let line = location(of: "Paragraph number 150.")

        harness.controller.scroll(toLine: line)
        harness.layout()

        #expect(abs(try top(of: line) - (origin + 120)) < 1)
        #expect(harness.controller.place.top == line)
    }

    @Test func aSavedPlaceComesBackUnderTheInsetNotBehindIt() throws {
        harness.controller.apply(topInset: 120)
        harness.controller.scroll(toLine: location(of: "Paragraph number 90."))
        harness.layout()
        let saved = harness.controller.place
        #expect(saved.top > 0)

        harness.controller.scroll(toLine: location(of: "Paragraph number 10."))
        harness.layout()
        harness.controller.scroll(toLine: saved.top)
        harness.layout()

        #expect(harness.controller.place.top == saved.top)
        let lineTop = try top(of: saved.top)
        #expect(lineTop >= origin + 120 - 1)
        #expect(lineTop < origin + 120 + 30)
    }

    @Test func aHeadingJumpLandsUnderTheInset() throws {
        let harness = EditorHarness(markdown: (1...60).map { "## Part \($0)\n\nParagraph of part \($0)." }.joined(separator: "\n\n"))
        harness.controller.apply(topInset: 120)
        let heading = (harness.text as NSString).range(of: "Part 40").location

        harness.controller.jumpToHeading(at: heading)
        harness.layout()

        let layout = try #require(harness.textView.textLayoutManager)
        let start = try #require(layout.location(layout.documentRange.location, offsetBy: heading))
        let fragment = try #require(layout.textLayoutFragment(for: start))
        let headingTop = fragment.layoutFragmentFrame.minY + harness.textView.textContainerOrigin.y
        let visibleTop = harness.controller.scrollView.contentView.bounds.minY + 120
        #expect(headingTop >= visibleTop)
        #expect(headingTop - visibleTop < 40)
    }
}
