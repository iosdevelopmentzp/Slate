import CoreGraphics
import Testing
@testable import SlateEditor

@Suite struct ScrollEdgeTests {
    private let edge = ScrollEdge(threshold: 80)

    @Test func noThresholdNeverPasses() {
        let edge = ScrollEdge(threshold: 0)

        #expect(edge.isPast(offset: 500, wasPast: false) == false)
        #expect(edge.isPast(offset: 500, wasPast: true) == false)
    }

    @Test func passesAtTheThreshold() {
        #expect(edge.isPast(offset: 79, wasPast: false) == false)
        #expect(edge.isPast(offset: 80, wasPast: false))
        #expect(edge.isPast(offset: 400, wasPast: false))
    }

    @Test func staysPastInsideTheBand() {
        #expect(edge.isPast(offset: 79, wasPast: true))
        #expect(edge.isPast(offset: 80 - ScrollEdge.band + 1, wasPast: true))
    }

    @Test func comesBackBelowTheBand() {
        #expect(edge.isPast(offset: 80 - ScrollEdge.band, wasPast: true) == false)
        #expect(edge.isPast(offset: 0, wasPast: true) == false)
    }

    @Test func aSmallMoveAtTheEdgeDoesNotFlip() {
        var isPast = false
        for offset: CGFloat in [70, 80, 76, 81, 72, 79, 69, 75] {
            isPast = edge.isPast(offset: offset, wasPast: isPast)
        }

        #expect(isPast)
    }
}
