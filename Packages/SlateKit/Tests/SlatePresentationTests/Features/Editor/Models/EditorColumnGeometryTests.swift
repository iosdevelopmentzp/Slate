import CoreGraphics
import SlateUI
import Testing
@testable import SlatePresentation

@MainActor
@Suite struct EditorColumnGeometryTests {
    @Test func aWidePageCentresTheTextColumn() {
        let geometry = EditorColumnGeometry(pageWidth: 1000, isWide: false)

        #expect(geometry.width == TokenLayout.textWidth + TokenSpacing.xxl * 2)
        #expect(geometry.leading == (1000 - geometry.width) / 2)
        #expect(geometry.contentWidth == TokenLayout.textWidth)
    }

    @Test func aNarrowPageUsesItsWholeWidth() {
        let geometry = EditorColumnGeometry(pageWidth: 500, isWide: false)

        #expect(geometry.width == 500)
        #expect(geometry.leading == 0)
        #expect(geometry.contentWidth == 500 - TokenSpacing.xxl * 2)
    }

    @Test func fullWidthUsesTheWholePage() {
        let geometry = EditorColumnGeometry(pageWidth: 1000, isWide: true)

        #expect(geometry.width == 1000)
        #expect(geometry.leading == 0)
    }

    @Test func fullWidthMovesOnlyTheLeadingEdgeAtTheStart() {
        let narrow = EditorColumnGeometry(pageWidth: 1000, isWide: false)
        let wide = EditorColumnGeometry(pageWidth: 1000, isWide: true)

        #expect(narrow.leading > wide.leading)
        #expect(narrow.width < wide.width)
    }
}
