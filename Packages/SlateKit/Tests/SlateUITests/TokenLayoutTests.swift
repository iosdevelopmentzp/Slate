import CoreGraphics
import Testing
@testable import SlateUI

@Suite struct TokenLayoutTests {
    @Test func windowControlsHoldTheWindowButtonsAndTwoColumnButtons() {
        #expect(TokenLayout.windowControls == TokenLayout.windowButtons + 2 * TokenLayout.controlSmall + TokenSpacing.xs + TokenSpacing.l)
    }

    @Test func popoverWidthsFollowTheThreeSteps() {
        #expect(BlockPopoverWidth.allCases.map(\.points) == [320, 400, 640])
    }

    @Test func controlSizesMatchTheTwoButtonSides() {
        #expect(BlockControlSize.small.side == 24)
        #expect(BlockControlSize.regular.side == 28)
    }
}
