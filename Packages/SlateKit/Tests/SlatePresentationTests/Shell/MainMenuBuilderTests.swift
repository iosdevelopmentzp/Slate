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

    @Test func theFormatMenuGroupsItsItemsInSubmenus() throws {
        let menu = MainMenuBuilder(app: [], file: [], note: [], go: [], view: [], appearance: [], target: MenuTarget()).build()
        let format = try #require(menu.item(withTitle: "Format")?.submenu)

        #expect(format.items.map(\.title) == [
            "Style", "List", "Quote", "Callout", "",
            "Bold", "Italic", "Strikethrough", "Highlight", "Text Colour", "",
            "Insert", "Format JSON",
        ])
        #expect(format.item(withTitle: "Style")?.submenu?.items.map(\.title) == ["Title", "Heading", "Subheading", "Body", "Code Block"])
        #expect(format.item(withTitle: "List")?.submenu?.items.map(\.title) == ["Checklist", "Bulleted List", "Numbered List", "", "Indent", "Outdent"])
        #expect(format.item(withTitle: "Insert")?.submenu?.items.map(\.title) == ["Link", "Image", "Attach File", "Table", "Divider", "", "Screenshot", "Simulator Screenshot"])
    }

    @Test func findInNoteLivesInTheNoteMenuOnly() throws {
        let menu = MainMenuBuilder(app: [], file: [], note: [], go: [], view: [], appearance: [], target: MenuTarget()).build()
        let edit = try #require(menu.item(withTitle: "Edit")?.submenu)

        #expect(edit.item(withTitle: "Find in Note") == nil)
        #expect(menu.item(withTitle: "Window")?.submenu?.items.first?.title == "Minimise")
    }

    @Test func aGroupStartsWithASeparator() throws {
        let note = [
            MainMenuBuilder.Command(title: "A", startsGroup: true) {},
            MainMenuBuilder.Command(title: "B") {},
            MainMenuBuilder.Command(title: "C", startsGroup: true) {},
        ]
        let menu = MainMenuBuilder(app: [], file: [], note: note, go: [], view: [], appearance: [], target: MenuTarget()).build()

        #expect(menu.item(withTitle: "Note")?.submenu?.items.map(\.title) == ["A", "B", "", "C"])
    }

    @Test func anItemTakesItsTitleAndStateWhenItIsChecked() throws {
        var isOn = false
        let target = MenuTarget()
        let view = [MainMenuBuilder.Command(title: "Show", isEnabled: { isOn }, liveTitle: { isOn ? "Hide" : "Show" }) {}]
        let menu = MainMenuBuilder(app: [], file: [], note: [], go: [], view: view, appearance: [], target: target).build()
        let item = try #require(menu.item(withTitle: "View")?.submenu?.items.first)

        #expect(target.validateMenuItem(item) == false)
        isOn = true
        #expect(target.validateMenuItem(item))
        #expect(item.title == "Hide")
    }

    @Test func childrenAreBuiltWhenTheSubmenuOpens() throws {
        var builds = 0
        var chosen: [String] = []
        let target = MenuTarget()
        let parent = MainMenuBuilder.Command(title: "Move to", children: {
            builds += 1
            return ["Inbox", "Archive"].map { title in MainMenuBuilder.Command(title: title) { chosen.append(title) } }
        }, run: {})
        let menu = MainMenuBuilder(app: [], file: [], note: [parent], go: [], view: [], appearance: [], target: target).build()
        let move = try #require(menu.item(withTitle: "Note")?.submenu?.item(withTitle: "Move to")?.submenu)

        #expect(builds == 0)
        move.delegate?.menuNeedsUpdate?(move)
        move.delegate?.menuNeedsUpdate?(move)

        #expect(builds == 2)
        #expect(move.items.map(\.title) == ["Inbox", "Archive"])
        move.performActionForItem(at: 1)
        #expect(chosen == ["Archive"])
    }

    private func commandItems(in menu: NSMenu) -> [NSMenuItem] {
        menu.items.flatMap { item in
            item.submenu.map(commandItems) ?? (item.target is MenuTarget ? [item] : [])
        }
    }
}
