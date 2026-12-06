import Foundation
import SlateDomain
import SlateMocks
import SlateTestSupport
import Testing
@testable import SlatePresentation

@MainActor
@Suite struct EditorStoreCalmTests {
    private let harness = StoreHarness()

    private func type(for seconds: TimeInterval) {
        let clock = harness.spies.clock
        let start = clock.current
        for offset in stride(from: 0, through: seconds, by: 0.25) {
            clock.current = start.addingTimeInterval(offset)
            harness.editor.calmTyped()
        }
    }

    @Test func thePageGoesQuietAfterTwoSecondsOfTypingOnTheClock() {
        type(for: 1.75)
        #expect(harness.editor.isPageQuiet == false)

        type(for: 0.5)
        #expect(harness.editor.isPageQuiet)
    }

    @Test func aPointerMoveBringsTheBarsBack() {
        type(for: 2.5)

        harness.editor.calmWake()

        #expect(harness.editor.isPageQuiet == false)
    }

    @Test func theScrollEdgeFoldsTheHeader() {
        harness.editor.scrollEdgeChanged(true)
        #expect(harness.editor.isHeaderFolded)

        harness.editor.scrollEdgeChanged(false)
        #expect(harness.editor.isHeaderFolded == false)
    }

    @Test func theKeyTurnsTheTrialOff() {
        harness.keyValues.set("0", forKey: "editor.calmPage")

        type(for: 4)
        harness.editor.scrollEdgeChanged(true)

        #expect(harness.editor.isPageQuiet == false)
        #expect(harness.editor.isHeaderFolded == false)
    }
}
