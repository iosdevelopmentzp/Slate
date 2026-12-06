import CoreGraphics
import Testing
@testable import SlateEditor

@Suite struct CalloutBandTests {
    private let full = CGRect(x: 0, y: 0, width: 400, height: 30)

    @Test func aMiddleLineFillsItsWholeHeight() {
        #expect(CalloutBand.rect(in: full, isStart: false, isEnd: false) == full)
    }

    @Test func theTitleLineLeavesHalfTheGapAbove() {
        #expect(CalloutBand.rect(in: full, isStart: true, isEnd: false) == CGRect(x: 0, y: 3, width: 400, height: 27))
    }

    @Test func theLastLineLeavesHalfTheGapBelow() {
        #expect(CalloutBand.rect(in: full, isStart: false, isEnd: true) == CGRect(x: 0, y: 0, width: 400, height: 27))
    }

    @Test func twoCalloutsThatFollowEachOtherHaveTheFullGapBetweenThem() {
        let first = CalloutBand.rect(in: CGRect(x: 0, y: 0, width: 400, height: 30), isStart: true, isEnd: true)
        let second = CalloutBand.rect(in: CGRect(x: 0, y: 30, width: 400, height: 30), isStart: true, isEnd: true)

        #expect(second.minY - first.maxY == EditorMetrics.Callout.gap)
        #expect(EditorMetrics.Callout.gap == 6)
    }

    @Test func aVeryLowLineNeverGetsANegativeHeight() {
        #expect(CalloutBand.rect(in: CGRect(x: 0, y: 0, width: 400, height: 4), isStart: true, isEnd: true).height == 0)
    }

    @Test func thePathKeepsItsCornersInsideTheBand() {
        let band = CGRect(x: 0, y: 0, width: 400, height: 10)

        let path = CalloutBand.path(band, top: 8, bottom: 8)

        let box = path.boundingBoxOfPath
        #expect(abs(box.minY - band.minY) < 0.001)
        #expect(abs(box.maxY - band.maxY) < 0.001)
        #expect(abs(box.width - band.width) < 0.001)
    }
}
