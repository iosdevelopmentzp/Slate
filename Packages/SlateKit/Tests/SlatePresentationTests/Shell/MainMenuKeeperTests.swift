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

        NSApp.mainMenu = NSMenu(title: "Other")

        try await waitUntil { NSApp.mainMenu?.title == "Slate 2" }
        #expect(builds == 2)
    }

    @Test func aStoppedKeeperLeavesTheOtherMenu() async {
        var builds = 0
        let keeper = MainMenuKeeper {
            builds += 1
            return NSMenu(title: "Slate")
        }
        keeper.install()
        keeper.stop()

        NSApp.mainMenu = NSMenu(title: "Other")
        await Task.yield()
        await Task.yield()

        #expect(NSApp.mainMenu?.title == "Other")
        #expect(builds == 1)
    }
}
