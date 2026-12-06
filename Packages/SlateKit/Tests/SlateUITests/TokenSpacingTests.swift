import CoreGraphics
import Testing
@testable import SlateUI

@Suite struct TokenSpacingTests {
    @Test func scaleGrowsInOrder() {
        let scale = [TokenSpacing.xxs, TokenSpacing.xs, TokenSpacing.s, TokenSpacing.m, TokenSpacing.l, TokenSpacing.xl, TokenSpacing.xxl, TokenSpacing.xxxl]

        #expect(scale == [2, 4, 6, 8, 12, 16, 24, 32])
    }
}
