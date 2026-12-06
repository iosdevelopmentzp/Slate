import AppKit
import Testing
@testable import SlatePresentation

@MainActor
@Suite struct MainMenuBuilderTests {
    @Test func viewMenuOffersTheAppearanceWithTheCurrentChoiceTicked() throws {
        var current = AppAppearance.system
        let target = MenuTarget()
        let appearance = AppAppearance.allCases.map { choice in
            MainMenuBuilder.Command(title: choice.title, key: "", modifiers: [], isOn: { current == choice }) { current = choice }
        }
        let menu = MainMenuBuilder(app: [], file: [], note: [], go: [], view: [], appearance: appearance, target: target).build()

        let view = try #require(menu.item(withTitle: "View")?.submenu)
        let submenu = try #require(view.item(withTitle: "Appearance")?.submenu)
        #expect(submenu.items.map(\.title) == ["Match the system", "Light", "Dark"])

        let dark = submenu.items[2]
        target.runCommand(dark)
        #expect(current == .dark)
        submenu.items.forEach { _ = target.validateMenuItem($0) }
        #expect(submenu.items.map(\.state) == [.off, .off, .on])
    }

    @Test func everyCommandRunsWhenItsItemIsChosenFromTheMenu() {
        var runs: [String] = []
        let command: (String) -> MainMenuBuilder.Command = { title in
            MainMenuBuilder.Command(title: title, key: "", modifiers: []) { runs.append(title) }
        }
        let titles = ["App", "File", "Note", "Go", "View", "Appearance"]
        let target = MenuTarget()
        let menu = MainMenuBuilder(
            app: [command("App")],
            file: [command("File")],
            note: [command("Note")],
            go: [command("Go")],
            view: [command("View")],
            appearance: [command("Appearance")],
            target: target
        ).build()

        commandItems(in: menu).forEach { item in
            guard let owner = item.menu else { return }
            owner.performActionForItem(at: owner.index(of: item))
        }

        #expect(runs.sorted() == titles.sorted())
    }

    private func commandItems(in menu: NSMenu) -> [NSMenuItem] {
        menu.items.flatMap { item in
            item.submenu.map(commandItems) ?? (item.target is MenuTarget ? [item] : [])
        }
    }
}
