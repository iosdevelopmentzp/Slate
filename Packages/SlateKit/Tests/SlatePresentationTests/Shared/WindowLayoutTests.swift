import Foundation
import SlateMocks
import Testing
@testable import SlatePresentation

@MainActor
@Suite struct WindowLayoutTests {
    @Test func startsWithTheDefaultSize() {
        let layout = WindowLayout(store: InMemoryKeyValueStore())

        #expect(layout.size == WindowLayout.defaultSize)
        #expect(layout.isWindowOpen)
    }

    @Test func tooSmallStoredSizeGrowsToTheMinimum() {
        let store = InMemoryKeyValueStore()
        store.set([100, 100], forKey: "window.size")

        let layout = WindowLayout(store: store)

        #expect(layout.size == WindowLayout.minimumSize)
    }

    @Test func sizeAndAHiddenWindowAreRemembered() {
        let store = InMemoryKeyValueStore()
        let first = WindowLayout(store: store)

        first.size = CGSize(width: 900, height: 600)
        first.isWindowOpen = false
        let second = WindowLayout(store: store)

        #expect(second.size == CGSize(width: 900, height: 600))
        #expect(second.isWindowOpen == false)
    }

    @Test func listWidthAndSidebarAreRemembered() {
        let store = InMemoryKeyValueStore()
        let first = WindowLayout(store: store)
        #expect(first.listWidth == WindowLayout.defaultListWidth)
        #expect(first.showsSidebar)

        first.resize(.list, to: 380)
        first.finishResize(.list)
        first.showsSidebar = false
        let second = WindowLayout(store: store)

        #expect(second.listWidth == 380)
        #expect(second.showsSidebar == false)
    }

    @Test func aHiddenNotesListIsRemembered() {
        let store = InMemoryKeyValueStore()
        let first = WindowLayout(store: store)
        #expect(first.showsList)

        first.showsList = false

        #expect(WindowLayout(store: store).showsList == false)
    }

    @Test func listWidthStaysInItsRange() {
        #expect(WindowLayout.clampedListWidth(100) == 260)
        #expect(WindowLayout.clampedListWidth(900) == 420)
        #expect(WindowLayout.clampedListWidth(300.4) == 300)
    }

    @Test func sidebarWidthIsRemembered() {
        let store = InMemoryKeyValueStore()
        let first = WindowLayout(store: store)
        #expect(first.sidebarWidth == WindowLayout.defaultSidebarWidth)

        first.resize(.sidebar, to: 260)
        first.finishResize(.sidebar)
        let second = WindowLayout(store: store)

        #expect(second.sidebarWidth == 260)
    }

    @Test func sidebarWidthStaysInItsRange() {
        #expect(WindowLayout.clampedSidebarWidth(100) == 180)
        #expect(WindowLayout.clampedSidebarWidth(900) == 300)
        #expect(WindowLayout.clampedSidebarWidth(240.4) == 240)
    }

    @Test func aWidthIsSavedOnlyWhenTheDragEnds() {
        let store = InMemoryKeyValueStore()
        let layout = WindowLayout(store: store)

        layout.resize(.sidebar, to: 240)
        layout.resize(.sidebar, to: 250)

        #expect(layout.sidebarWidth == 250)
        #expect(WindowLayout(store: store).sidebarWidth == WindowLayout.defaultSidebarWidth)

        layout.finishResize(.sidebar)

        #expect(WindowLayout(store: store).sidebarWidth == 250)
    }

    @Test func aResizeStaysInItsRange() {
        let layout = WindowLayout(store: InMemoryKeyValueStore())

        layout.resize(.list, to: 900)
        layout.resize(.sidebar, to: 10)

        #expect(layout.listWidth == 420)
        #expect(layout.sidebarWidth == 180)
    }

    @Test func aResetGoesBackToTheDefaultAndIsSaved() {
        let store = InMemoryKeyValueStore()
        let layout = WindowLayout(store: store)
        layout.resize(.list, to: 400)
        layout.finishResize(.list)

        layout.resetWidth(of: .list)

        #expect(layout.listWidth == WindowLayout.defaultListWidth)
        #expect(WindowLayout(store: store).listWidth == WindowLayout.defaultListWidth)
    }

    @Test func aNarrowWindowHidesTheSidebarAndAWideOneBringsItBack() {
        let layout = WindowLayout(store: InMemoryKeyValueStore())

        layout.windowWidthChanged(to: 899)
        #expect(layout.isNarrow)
        #expect(layout.showsSidebar == false)

        layout.windowWidthChanged(to: 900)
        #expect(layout.isNarrow == false)
        #expect(layout.showsSidebar)
    }

    @Test func theNarrowRuleIsNotSaved() {
        let store = InMemoryKeyValueStore()
        let layout = WindowLayout(store: store)

        layout.windowWidthChanged(to: 820)

        #expect(layout.showsSidebar == false)
        #expect(WindowLayout(store: store).showsSidebar)
    }

    @Test func aSidebarTheUserHidStaysHiddenInAWideWindow() {
        let layout = WindowLayout(store: InMemoryKeyValueStore())
        layout.showsSidebar = false

        layout.windowWidthChanged(to: 820)
        layout.windowWidthChanged(to: 1200)

        #expect(layout.showsSidebar == false)
    }

    @Test func theUserCanShowTheSidebarInANarrowWindow() {
        let layout = WindowLayout(store: InMemoryKeyValueStore())
        layout.windowWidthChanged(to: 820)

        layout.showsSidebar.toggle()

        #expect(layout.showsSidebar)
        layout.windowWidthChanged(to: 850)
        #expect(layout.showsSidebar)
    }

    @Test func theChoiceInANarrowWindowEndsWhenTheWindowIsWideAgain() {
        let layout = WindowLayout(store: InMemoryKeyValueStore())
        layout.windowWidthChanged(to: 820)
        layout.showsSidebar = true

        layout.windowWidthChanged(to: 1000)
        layout.windowWidthChanged(to: 820)

        #expect(layout.showsSidebar == false)
    }

    @Test func hidingTheSidebarInANarrowWindowIsSaved() {
        let store = InMemoryKeyValueStore()
        let layout = WindowLayout(store: store)
        layout.windowWidthChanged(to: 820)
        layout.showsSidebar = true

        layout.showsSidebar.toggle()

        #expect(layout.showsSidebar == false)
        #expect(WindowLayout(store: store).showsSidebar == false)
    }
}
