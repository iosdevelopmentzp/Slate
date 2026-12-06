import SwiftUI
import Testing
@testable import SlateUI

@Suite struct ThemeTests {
    @Test func surfaceAndBaseDiffer() {
        #expect(Theme.surface != Theme.base)
    }

    @Test func colourNamesPointToTheirTokens() {
        #expect(Theme.base == TokenColor.planeList)
        #expect(Theme.surface == TokenColor.page)
        #expect(Theme.border == TokenColor.separator)
        #expect(Theme.text == TokenColor.textPrimary)
        #expect(Theme.secondaryText == TokenColor.textSecondary)
        #expect(Theme.selection == TokenColor.accent)
        #expect(Theme.warning == TokenColor.warning)
    }

    @Test func radiusNamesKeepTheirValues() {
        #expect(Theme.fieldRadius == TokenRadius.control)
        #expect(Theme.pillRadius == TokenRadius.row)
        #expect(Theme.cardRadius == TokenRadius.card)
        #expect(Theme.panelRadius == TokenRadius.panel)
        #expect(Theme.quickNoteRadius == TokenRadius.float)
        #expect([Theme.fieldRadius, Theme.pillRadius, Theme.cardRadius, Theme.panelRadius, Theme.quickNoteRadius] == [6, 8, 10, 12, 14])
    }

    @Test func spacingNamesKeepTheirValues() {
        #expect(Theme.cardPadding == TokenSpacing.l)
        #expect(Theme.cardGap == TokenSpacing.s)
        #expect(Theme.columnPadding == TokenSpacing.l)
        #expect([Theme.cardPadding, Theme.cardGap, Theme.columnPadding] == [12, 6, 12])
    }
}
