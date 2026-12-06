import AppKit
import Testing
@testable import SlateEditor

@MainActor
@Suite struct TableEdgeFadeTests {
    private var wideNote: String {
        let header = (1...8).map { "Column \($0) with a long title" }
        let row = (1...8).map { "Value \($0) that is long enough" }
        return "| " + header.joined(separator: " | ") + " |\n|" + String(repeating: "---|", count: 8) + "\n| " + row.joined(separator: " | ") + " |\n"
    }

    private func fade(_ view: NSView, _ edge: TableEdgeFade.Edge) -> TableEdgeFade? {
        view.subviews.compactMap { $0 as? TableEdgeFade }.first { $0.edge == edge }
    }

    @Test func aTableThatFitsShowsNoFade() {
        #expect(TableEdgeFade.shows(edge: .leading, offset: 0, maxOffset: 0) == false)
        #expect(TableEdgeFade.shows(edge: .trailing, offset: 0, maxOffset: 0) == false)
    }

    @Test func aCutTableFadesOnlyTheEdgesWithMoreContent() {
        #expect(TableEdgeFade.shows(edge: .leading, offset: 0, maxOffset: 300) == false)
        #expect(TableEdgeFade.shows(edge: .trailing, offset: 0, maxOffset: 300))
        #expect(TableEdgeFade.shows(edge: .leading, offset: 120, maxOffset: 300))
        #expect(TableEdgeFade.shows(edge: .trailing, offset: 120, maxOffset: 300))
        #expect(TableEdgeFade.shows(edge: .trailing, offset: 300, maxOffset: 300) == false)
    }

    @Test func theFadeSitsAtTheVisibleEdge() {
        let leading = TableEdgeFade.frame(edge: .leading, offset: 100, visibleWidth: 600, height: 80)
        let trailing = TableEdgeFade.frame(edge: .trailing, offset: 100, visibleWidth: 600, height: 80)

        #expect(leading == CGRect(x: 100, y: 0, width: TableEdgeFade.width, height: 80))
        #expect(trailing == CGRect(x: 700 - TableEdgeFade.width, y: 0, width: TableEdgeFade.width, height: 80))
    }

    @Test func aWideTableFadesItsCutEdgeAndFollowsTheScroll() throws {
        let harness = EditorHarness(markdown: wideNote)
        let view = try #require(harness.table()?.loadedView)

        view.scroll(to: 0)

        #expect(fade(view, .trailing)?.isHidden == false)
        #expect(fade(view, .leading)?.isHidden == true)

        view.scroll(to: view.maxScrollOffset)

        #expect(fade(view, .trailing)?.isHidden == true)
        #expect(fade(view, .leading)?.isHidden == false)
        #expect(fade(view, .leading)?.frame.minX == view.scrollOffset)
        #expect(view.clipsToBounds)
    }

    @Test func aNarrowTableGetsNoFadeView() throws {
        let harness = EditorHarness(markdown: "| a | b |\n|---|---|\n| 1 | 2 |\n")
        let view = try #require(harness.table()?.loadedView)

        view.scroll(to: 0)

        #expect(view.subviews.contains { $0 is TableEdgeFade } == false)
    }
}
