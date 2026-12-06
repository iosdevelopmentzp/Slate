import CoreGraphics
import Testing
@testable import SlateUI

@Suite struct TokenRadiusTests {
    @Test func stepsGrowFromControlToFloat() {
        #expect(TokenRadius.steps == [6, 8, 10, 12, 14])
        #expect(TokenRadius.steps == TokenRadius.steps.sorted())
    }

    @Test func innerRadiusIsTheOuterRadiusLessThePadding() {
        #expect(TokenRadius.inner(outer: TokenRadius.panel, padding: TokenSpacing.xs) == 8)
    }

    @Test func innerRadiusIsNeverUnderFour() {
        #expect(TokenRadius.inner(outer: TokenRadius.card, padding: TokenSpacing.l) == 4)
        #expect(TokenRadius.inner(outer: TokenRadius.control, padding: TokenSpacing.xxl) == 4)
    }
}
