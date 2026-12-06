import CoreGraphics
import SlateUI
import Testing
@testable import SlatePresentation

@MainActor
@Suite struct ShellColumnGeometryTests {
    @Test func allColumnsSitSideBySide() {
        let geometry = ShellColumnGeometry(sidebarWidth: 220, listWidth: 320, showsSidebar: true, showsList: true)

        #expect(geometry.listX == 220)
        #expect(geometry.detailX == 540)
    }

    @Test func aHiddenListMovesBehindTheSidebar() {
        let geometry = ShellColumnGeometry(sidebarWidth: 220, listWidth: 320, showsSidebar: true, showsList: false)

        #expect(geometry.listX == -100)
        #expect(geometry.detailX == 220)
    }

    @Test func withoutTheSidebarTheListStartsAtTheEdge() {
        let geometry = ShellColumnGeometry(sidebarWidth: 220, listWidth: 320, showsSidebar: false, showsList: true)

        #expect(geometry.listX == 0)
        #expect(geometry.detailX == 320)
    }

    @Test func withBothHiddenThePageFillsTheWindow() {
        let geometry = ShellColumnGeometry(sidebarWidth: 220, listWidth: 320, showsSidebar: false, showsList: false)

        #expect(geometry.detailX == 0)
    }

    @Test func onlyTheFirstColumnMakesRoomForTheWindowControls() {
        #expect(ShellColumnGeometry.toolbarInset(at: 0) + TokenSpacing.l == TokenLayout.windowControls)
        #expect(ShellColumnGeometry.toolbarInset(at: 220) == 0)
        #expect(ShellColumnGeometry.toolbarInset(at: 540) == 0)
    }
}
