import AppKit
import Testing
@testable import SlateEditor

@MainActor
@Suite struct RichTextControllerCalloutTests {
    @Test func aParagraphBecomesACalloutWithAnEmptyTitle() {
        let harness = EditorHarness(markdown: "Before\n\nAsk the team\n")
        harness.selectText("Ask")

        harness.controller.perform(.callout("QUESTION"))
        harness.controller.flush()

        #expect(harness.markdown == "Before\n\n> [!QUESTION]\n> Ask the team\n")
    }

    @Test func choosingAnotherKindChangesTheWholeCallout() {
        let harness = EditorHarness(markdown: "> [!NOTE] Title\n> one\n>\n> two\n")
        harness.selectText("two")

        harness.controller.perform(.callout("WARNING"))
        harness.controller.flush()

        #expect(harness.markdown == "> [!WARNING] Title\n> one\n>\n> two\n")
    }

    @Test func returnInTheTitleStartsTheBody() {
        let harness = EditorHarness(markdown: "> [!TIP] Title\n> body\n")
        harness.selectText("Title")
        harness.select(5)

        harness.type("\nfirst")
        harness.controller.flush()

        #expect(harness.markdown == "> [!TIP] Title\n> first\n>\n> body\n")
    }

    private func fragment(_ harness: EditorHarness, at needle: String) -> RichLayoutFragment? {
        let location = (harness.text as NSString).range(of: needle).location
        guard let layout = harness.textView.textLayoutManager,
              let start = layout.location(layout.documentRange.location, offsetBy: location)
        else { return nil }
        return layout.textLayoutFragment(for: start) as? RichLayoutFragment
    }

    @Test func theLastLineOfACalloutEndsItsBand() {
        let harness = EditorHarness(markdown: "> [!NOTE] Title\n> one\n>\n> two\n\nAfter\n")

        #expect(fragment(harness, at: "Title")?.isCalloutEnd == false)
        #expect(fragment(harness, at: "one")?.isCalloutEnd == false)
        #expect(fragment(harness, at: "two")?.isCalloutEnd == true)
    }

    @Test func fiveCalloutsInARowEachEndTheirBand() {
        let kinds = ["NOTE", "TIP", "WARNING", "QUESTION", "IMPORTANT"]
        let harness = EditorHarness(markdown: kinds.map { "> [!\($0)] Title \($0)\n> body \($0)\n" }.joined(separator: "\n"))

        for kind in kinds {
            #expect(fragment(harness, at: "Title \(kind)")?.isCalloutEnd == false)
            #expect(fragment(harness, at: "body \(kind)")?.isCalloutEnd == true)
        }
    }

    @Test func returnThatLeavesACalloutEndsTheBandOnTheLineAbove() {
        let harness = EditorHarness(markdown: "> [!NOTE] Title\n> one\n\nAfter\n")
        harness.caret(after: "one")

        harness.type("\n")

        #expect(fragment(harness, at: "one")?.isCalloutEnd == false)

        harness.type("\n")

        #expect(fragment(harness, at: "one")?.isCalloutEnd == true)
        #expect(harness.markdown == "> [!NOTE] Title\n> one\n\n\nAfter\n")
    }
}
