import AppKit
import SlateTestSupport
import Testing
@testable import SlatePresentation

@MainActor
@Suite(.serialized) struct MainMenuKeeperTests {
    @Test func theMenuComesBackWhenAnotherMenuReplacesIt() async throws {
        var builds = 0
        let keeper = MainMenuKeeper {
            builds += 1
            return NSMenu(title: "Slate \(builds)")
        }
        keeper.install()
        defer { keeper.stop() }

        NSApplication.shared.mainMenu = NSMenu(title: "Other")

        try await waitUntil { NSApplication.shared.mainMenu?.title == "Slate 2" }
        #expect(builds == 2)
    }

    @Test func aMenuThatLostItsItemsIsBuiltAgain() {
        var builds = 0
        let keeper = MainMenuKeeper {
            builds += 1
            let menu = NSMenu(title: "Slate \(builds)")
            menu.addItem(NSMenuItem(title: "Note", action: nil, keyEquivalent: ""))
            return menu
        }
        keeper.install()
        defer { keeper.stop() }

        NSApplication.shared.mainMenu?.removeAllItems()
        NSApplication.shared.mainMenu?.addItem(NSMenuItem(title: "View", action: nil, keyEquivalent: ""))
        keeper.install()

        #expect(builds == 2)
        #expect(NSApplication.shared.mainMenu?.items.map(\.title) == ["Note"])
    }

    @Test func installingAgainKeepsTheBuiltMenu() {
        var builds = 0
        let keeper = MainMenuKeeper {
            builds += 1
            return NSMenu(title: "Slate \(builds)")
        }
        keeper.install()
        defer { keeper.stop() }

        keeper.install()
        keeper.install()

        #expect(builds == 1)
        #expect(NSApplication.shared.mainMenu?.title == "Slate 1")
    }

    @Test func rebuildMakesANewMenu() {
        var builds = 0
        let keeper = MainMenuKeeper {
            builds += 1
            return NSMenu(title: "Slate \(builds)")
        }
        keeper.install()
        defer { keeper.stop() }

        keeper.rebuild()

        #expect(builds == 2)
        #expect(NSApplication.shared.mainMenu?.title == "Slate 2")
    }

    @Test func aStoppedKeeperLeavesTheOtherMenu() async {
        var builds = 0
        let keeper = MainMenuKeeper {
            builds += 1
            return NSMenu(title: "Slate")
        }
        keeper.install()
        keeper.stop()

        NSApplication.shared.mainMenu = NSMenu(title: "Other")
        await Task.yield()
        await Task.yield()

        #expect(NSApplication.shared.mainMenu?.title == "Other")
        #expect(builds == 1)
    }
}
