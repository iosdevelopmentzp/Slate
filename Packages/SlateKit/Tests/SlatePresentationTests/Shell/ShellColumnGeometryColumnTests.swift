import CoreGraphics
import Testing
@testable import SlatePresentation

@MainActor
@Suite struct ShellColumnGeometryColumnTests {
    private let geometry = ShellColumnGeometry(sidebarWidth: 220, listWidth: 320, showsSidebar: true, showsList: true)

    @Test func aFieldIsInTheColumnUnderIt() {
        #expect(geometry.column(at: 100, isFieldEditor: true) == .sidebar)
        #expect(geometry.column(at: 300, isFieldEditor: true) == .list)
        #expect(geometry.column(at: 700, isFieldEditor: true) == .title)
    }

    @Test func aTextViewInThePageIsTheText() {
        #expect(geometry.column(at: 700, isFieldEditor: false) == .text)
    }

    @Test func hiddenColumnsHoldNothing() {
        let pageOnly = ShellColumnGeometry(sidebarWidth: 220, listWidth: 320, showsSidebar: false, showsList: false)

        #expect(pageOnly.column(at: 100, isFieldEditor: true) == .title)
        #expect(pageOnly.column(at: 100, isFieldEditor: false) == .text)
    }
}
