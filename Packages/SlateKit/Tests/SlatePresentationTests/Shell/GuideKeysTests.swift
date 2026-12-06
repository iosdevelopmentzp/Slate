import AppKit
import SlateDomain
import SlateTestSupport
import Testing
@testable import SlatePresentation

@MainActor
@Suite struct GuideKeysTests {
    private let harness = StoreHarness()

    private func mainMenu() -> NSMenu {
        let commands = MainMenuCommands(
            noteList: harness.noteList,
            search: harness.search,
            layout: harness.layout,
            vault: harness.vault,
            files: harness.files,
            editor: harness.editor,
            navigator: harness.navigator,
            settings: harness.settings
        )
        return MainMenuBuilder(
            app: [MainMenuBuilder.Command(title: "Settings…", key: ",", modifiers: [.command]) {}],
            file: commands.file {},
            note: commands.note(),
            go: commands.go(),
            view: commands.view(),
            appearance: commands.appearance(),
            target: MenuTarget()
        ).build()
    }

    private func items(in menu: NSMenu) -> [NSMenuItem] {
        menu.items.flatMap { item in [item] + (item.submenu.map(items) ?? []) }
    }

    private static func keys(of item: NSMenuItem) -> String? {
        guard item.keyEquivalent.isEmpty == false else { return nil }
        let modifiers = item.keyEquivalentModifierMask
        let marks: [(NSEvent.ModifierFlags, String)] = [(.control, "⌃"), (.option, "⌥"), (.shift, "⇧"), (.command, "⌘")]
        let prefix = marks.filter { modifiers.contains($0.0) }.map(\.1).joined()
        return prefix + key(item.keyEquivalent)
    }

    private static func key(_ equivalent: String) -> String {
        switch equivalent.unicodeScalars.first.map({ Int($0.value) }) {
        case NSUpArrowFunctionKey: "↑"
        case NSDownArrowFunctionKey: "↓"
        case NSLeftArrowFunctionKey: "←"
        case NSRightArrowFunctionKey: "→"
        case NSBackspaceCharacter, NSDeleteCharacter: "⌫"
        default: equivalent.uppercased()
        }
    }

    @Test func everyKeyOfTheMainMenuIsInTheTopicKeys() throws {
        let topic = try SlateGuide.topic("keys").text
        let keys = items(in: mainMenu()).compactMap(Self.keys)

        #expect(keys.count > 50)
        for key in Set(keys) {
            #expect(topic.contains("`\(key)`"), "\(key)")
        }
    }

    @Test func theKeysOfTheWindowAreInTheTopicKeys() throws {
        let topic = try SlateGuide.topic("keys").text

        for key in ["⌘F", "⌃F", "⇧⌘F", "⌥⌘↑", "⌥⌘↓", "⌥⌘N", "⌃⌥Space", "⌘1", "⌃Tab"] {
            #expect(topic.contains("`\(key)"), "\(key)")
        }
    }
}
