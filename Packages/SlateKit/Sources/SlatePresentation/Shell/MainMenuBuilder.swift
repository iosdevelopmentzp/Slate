import AppKit
import SlateEditor

@MainActor
struct MainMenuBuilder {
    struct Command {
        let title: String
        let key: String
        let modifiers: NSEvent.ModifierFlags
        var systemImage: String?
        var startsGroup = false
        var isOn: (() -> Bool)?
        var isEnabled: (() -> Bool)?
        var liveTitle: (() -> String)?
        var children: (() -> [Command])?
        let run: () -> Void

        init(
            title: String,
            key: String = "",
            modifiers: NSEvent.ModifierFlags = [],
            systemImage: String? = nil,
            startsGroup: Bool = false,
            isOn: (() -> Bool)? = nil,
            isEnabled: (() -> Bool)? = nil,
            liveTitle: (() -> String)? = nil,
            children: (() -> [Command])? = nil,
            run: @escaping () -> Void
        ) {
            self.title = title
            self.key = key
            self.modifiers = modifiers
            self.systemImage = systemImage
            self.startsGroup = startsGroup
            self.isOn = isOn
            self.isEnabled = isEnabled
            self.liveTitle = liveTitle
            self.children = children
            self.run = run
        }
    }

    let app: [Command]
    let file: [Command]
    let note: [Command]
    let go: [Command]
    let view: [Command]
    let appearance: [Command]
    let target: MenuTarget

    func build() -> NSMenu {
        let main = NSMenu()
        main.addItem(submenu("Slate", items: [
            standard("About Slate", #selector(NSApplication.orderFrontStandardAboutPanel(_:))),
            .separator(),
        ] + items(app) + [
            .separator(),
            standard("Hide Slate", #selector(NSApplication.hide(_:)), key: "h"),
            standard("Quit Slate", #selector(NSApplication.terminate(_:)), key: "q"),
        ]))
        main.addItem(submenu("File", items: items(file) + [.separator(), standard("Close Window", #selector(NSWindow.performClose(_:)), key: "w")]))
        main.addItem(submenu("Edit", items: editItems()))
        main.addItem(submenu("Format", items: formatItems()))
        main.addItem(submenu("Note", items: items(note)))
        main.addItem(submenu("Go", items: items(go)))
        main.addItem(submenu("View", items: items(view) + [.separator(), submenu("Appearance", items: items(appearance))]))
        let window = submenu("Window", items: [
            standard("Minimise", #selector(NSWindow.performMiniaturize(_:)), key: "m"),
            standard("Zoom", #selector(NSWindow.performZoom(_:))),
        ])
        main.addItem(window)
        NSApplication.shared.windowsMenu = window.submenu
        return main
    }

    private func editItems() -> [NSMenuItem] {
        [
            standard("Undo", Selector(("undo:")), key: "z"),
            standard("Redo", Selector(("redo:")), key: "z", modifiers: [.command, .shift]),
            .separator(),
            standard("Cut", #selector(NSText.cut(_:)), key: "x"),
            standard("Copy", #selector(NSText.copy(_:)), key: "c"),
            standard("Copy for Jira", EditorMenuActions.copyForJira),
            standard("Copy for Slack", EditorMenuActions.copyForSlack),
            standard("Paste", #selector(NSText.paste(_:)), key: "v"),
            standard("Paste as Table", EditorMenuActions.pasteTable),
            standard("Select All", #selector(NSText.selectAll(_:)), key: "a"),
            standard("Add Caret Above", EditorMenuActions.caretAbove, key: Self.arrow(NSUpArrowFunctionKey), modifiers: [.control, .shift]),
            standard("Add Caret Below", EditorMenuActions.caretBelow, key: Self.arrow(NSDownArrowFunctionKey), modifiers: [.control, .shift]),
            .separator(),
            standard("Go to Heading…", EditorMenuActions.outline, key: "o", modifiers: [.command, .shift]),
            standard("Collapse Section", EditorMenuActions.collapseSection, key: Self.arrow(NSLeftArrowFunctionKey), modifiers: [.command, .option]),
            standard("Expand Section", EditorMenuActions.expandSection, key: Self.arrow(NSRightArrowFunctionKey), modifiers: [.command, .option]),
            standard("Collapse All Sections", EditorMenuActions.collapseAllSections, key: Self.arrow(NSLeftArrowFunctionKey), modifiers: [.command, .option, .shift]),
            standard("Expand All Sections", EditorMenuActions.expandAllSections, key: Self.arrow(NSRightArrowFunctionKey), modifiers: [.command, .option, .shift]),
        ]
    }

    private func formatItems() -> [NSMenuItem] {
        [
            submenu("Style", items: [
                standard("Title", EditorMenuActions.title, key: "t", modifiers: [.command, .shift]),
                standard("Heading", EditorMenuActions.heading, key: "h", modifiers: [.command, .shift]),
                standard("Subheading", EditorMenuActions.subheading, key: "j", modifiers: [.command, .shift]),
                standard("Body", EditorMenuActions.body, key: "b", modifiers: [.command, .shift]),
                standard("Code Block", EditorMenuActions.monospaced, key: "m", modifiers: [.command, .shift]),
            ]),
            submenu("List", items: [
                standard("Checklist", EditorMenuActions.checklist, key: "l", modifiers: [.command, .shift]),
                standard("Bulleted List", EditorMenuActions.bulleted, key: "7", modifiers: [.command, .shift]),
                standard("Numbered List", EditorMenuActions.numbered, key: "9", modifiers: [.command, .shift]),
                .separator(),
                standard("Indent", EditorMenuActions.indent, key: "]"),
                standard("Outdent", EditorMenuActions.outdent, key: "["),
            ]),
            standard("Quote", EditorMenuActions.quote, key: "'"),
            CalloutMenu.item(),
            .separator(),
            standard("Bold", EditorMenuActions.bold, key: "b"),
            standard("Italic", EditorMenuActions.italic, key: "i"),
            standard("Strikethrough", EditorMenuActions.strikethrough, key: "x", modifiers: [.command, .shift]),
            ColorMenu.highlightItem(),
            ColorMenu.textColorItem(),
            .separator(),
            submenu("Insert", items: [
                standard("Link", EditorMenuActions.link, key: "k"),
                standard("Image", EditorMenuActions.image, key: "i", modifiers: [.command, .shift]),
                standard("Attach File", EditorMenuActions.file, key: "a", modifiers: [.command, .shift]),
                standard("Table", EditorMenuActions.table, key: "t", modifiers: [.command, .option]),
                standard("Divider", EditorMenuActions.divider),
                .separator(),
                standard("Screenshot", EditorMenuActions.screenshot, key: "s", modifiers: [.command, .shift]),
                standard("Simulator Screenshot", EditorMenuActions.simulatorScreenshot, key: "s", modifiers: [.command, .option, .shift]),
            ]),
            standard("Format JSON", EditorMenuActions.formatJSON, key: "j", modifiers: [.command, .option, .shift]),
        ]
    }

    private static func arrow(_ key: Int) -> String {
        String(UnicodeScalar(UInt16(key))!)
    }

    private func submenu(_ title: String, items: [NSMenuItem]) -> NSMenuItem {
        let item = NSMenuItem(title: title, action: nil, keyEquivalent: "")
        let menu = NSMenu(title: title)
        items.forEach(menu.addItem)
        item.submenu = menu
        return item
    }

    private func standard(_ title: String, _ action: Selector, key: String = "", modifiers: NSEvent.ModifierFlags = [.command]) -> NSMenuItem {
        let item = NSMenuItem(title: title, action: action, keyEquivalent: key)
        item.keyEquivalentModifierMask = modifiers
        return item
    }

    private func items(_ commands: [Command]) -> [NSMenuItem] {
        commands.enumerated().flatMap { index, command in
            command.startsGroup && index > 0 ? [.separator(), item(command)] : [item(command)]
        }
    }

    private func item(_ command: Command) -> NSMenuItem {
        let item = NSMenuItem(title: command.title, action: #selector(MenuTarget.runCommand(_:)), keyEquivalent: command.key)
        item.keyEquivalentModifierMask = command.modifiers
        item.target = target
        item.image = command.systemImage.flatMap { NSImage(systemSymbolName: $0, accessibilityDescription: nil) }
        let children = command.children.map { list in { items(list()) } }
        let action = MenuTarget.Action(run: command.run, isOn: command.isOn, isEnabled: command.isEnabled, liveTitle: command.liveTitle, children: children)
        item.representedObject = action
        if children != nil {
            item.action = nil
            let menu = NSMenu(title: command.title)
            menu.delegate = action
            item.submenu = menu
        }
        return item
    }
}
