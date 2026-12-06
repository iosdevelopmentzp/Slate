import AppKit
import Testing
@testable import SlateEditor

@Suite struct ParagraphDecorationTests {
    private func attributes(_ block: BlockAttributes) -> [NSAttributedString.Key: Any] {
        block.attributes
    }

    @Test func aBodyLineOfACalloutContinuesIt() {
        let block = BlockAttributes(kind: .quote, group: 1, callout: "NOTE")

        #expect(ParagraphDecoration.continuesCallout(attributes(block)))
    }

    @Test func theTitleOfANewCalloutDoesNotContinueTheOneAbove() {
        let block = BlockAttributes(kind: .quote, group: 2, callout: "TIP", isCalloutHeader: true)

        #expect(ParagraphDecoration.continuesCallout(attributes(block)) == false)
    }

    @Test func aListItemInsideACalloutContinuesIt() {
        let block = BlockAttributes(kind: .bullet, group: 1, callout: "NOTE", isQuoted: true)

        #expect(ParagraphDecoration.continuesCallout(attributes(block)))
    }

    @Test func aPlainParagraphOrAQuoteDoesNotContinueACallout() {
        #expect(ParagraphDecoration.continuesCallout(attributes(BlockAttributes())) == false)
        #expect(ParagraphDecoration.continuesCallout(attributes(BlockAttributes(kind: .quote, group: 1))) == false)
    }

    @Test func onlyACalloutHasAMarker() {
        #expect(ParagraphDecoration.callout(marker: "NOTE", header: false).calloutMarker == "NOTE")
        #expect(ParagraphDecoration.quote.calloutMarker == nil)
    }
}
