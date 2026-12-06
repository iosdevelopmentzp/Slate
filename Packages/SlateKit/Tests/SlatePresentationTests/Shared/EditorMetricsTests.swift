import AppKit
import SlateEditor
import SlateUI
import SwiftUI
import Testing

@Suite struct EditorMetricsTests {
    @Test func spacingEqualsTheTokens() {
        #expect(EditorMetrics.Spacing.xxs == TokenSpacing.xxs)
        #expect(EditorMetrics.Spacing.xs == TokenSpacing.xs)
        #expect(EditorMetrics.Spacing.s == TokenSpacing.s)
        #expect(EditorMetrics.Spacing.m == TokenSpacing.m)
        #expect(EditorMetrics.Spacing.l == TokenSpacing.l)
        #expect(EditorMetrics.Spacing.xl == TokenSpacing.xl)
        #expect(EditorMetrics.Spacing.xxl == TokenSpacing.xxl)
    }

    @Test func radiiEqualTheTokens() {
        #expect(EditorMetrics.Radius.control == TokenRadius.control)
        #expect(EditorMetrics.Radius.row == TokenRadius.row)
        #expect(EditorMetrics.Radius.card == TokenRadius.card)
        #expect(EditorMetrics.Radius.panel == TokenRadius.panel)
        #expect(EditorMetrics.Radius.float == TokenRadius.float)
        #expect(EditorMetrics.Radius.innerMinimum == TokenRadius.innerMinimum)
        #expect(EditorMetrics.Radius.inner(outer: 12, padding: 4) == TokenRadius.inner(outer: 12, padding: 4))
        #expect(EditorMetrics.Radius.inner(outer: 6, padding: 4) == TokenRadius.inner(outer: 6, padding: 4))
    }

    @Test func controlSizesEqualTheTokens() {
        #expect(EditorMetrics.Control.small == TokenLayout.controlSmall)
        #expect(EditorMetrics.Control.regular == TokenLayout.controlRegular)
        #expect(EditorMetrics.Control.iconColumn == TokenLayout.iconColumn)
        #expect(EditorMetrics.Control.rowHeight == TokenLayout.rowHeight)
    }

    @Test func fontSizesFollowTheTypeTable() {
        #expect(EditorMetrics.Font.body.pointSize == 13)
        #expect(EditorMetrics.Font.rowTitle.pointSize == 13)
        #expect(EditorMetrics.Font.secondary.pointSize == 12)
        #expect(EditorMetrics.Font.meta.pointSize == 11)
        #expect(EditorMetrics.Font.mono.pointSize == 12)
        #expect(EditorMetrics.FontSize.iconSmall == 12)
        #expect(EditorMetrics.FontSize.iconRegular == 13)
    }

    @Test func theFloatingShadowEqualsTheToken() {
        let token = TokenShadow.floating

        #expect(abs(Double(EditorMetrics.Shadow.opacity) - token.opacity) < 0.0001)
        #expect(EditorMetrics.Shadow.radius == token.radius)
        #expect(EditorMetrics.Shadow.y == token.y)
        #expect(EditorMetrics.Shadow.outlineWidth == token.outlineWidth)
    }

    @Test func theHoverMotionEqualsTheToken() {
        #expect(EditorMetrics.Motion.hoverOutMilliseconds == TokenMotion.hoverOut.milliseconds)
        #expect(EditorMetrics.Motion.restMilliseconds == TokenMotion.hoverOut.milliseconds)
        #expect(abs(Double(EditorMetrics.Opacity.disabled) - TokenColor.disabledOpacity) < 0.0001)
        #expect(abs(Double(EditorColors.warningFillOpacity) - TokenColor.tintFillOpacity) < 0.0001)
    }

    @Test(arguments: [false, true])
    func fillsEqualTheTokens(dark: Bool) {
        let pairs: [(NSColor, Color)] = [
            (EditorColors.pageColor, TokenColor.page),
            (EditorColors.hoverColor, TokenColor.hoverFill),
            (EditorColors.pressedColor, TokenColor.pressedFill),
            (EditorColors.selectionColor, TokenColor.selectionFill),
        ]
        for (editor, token) in pairs {
            #expect(resolved(editor, dark: dark) == resolved(NSColor(token), dark: dark))
        }
    }

    private func resolved(_ color: NSColor, dark: Bool) -> [CGFloat] {
        var components: [CGFloat] = []
        NSAppearance(named: dark ? .darkAqua : .aqua)?.performAsCurrentDrawingAppearance {
            let value = NSColor(cgColor: color.cgColor)?.usingColorSpace(.sRGB) ?? color
            components = [value.redComponent, value.greenComponent, value.blueComponent, value.alphaComponent].map { ($0 * 1000).rounded() / 1000 }
        }
        return components
    }
}
