import AppKit

@MainActor
final class MenuTarget: NSObject, NSMenuItemValidation {
    static let emptyTitle = "No other folders"

    final class Action: NSObject, NSMenuDelegate {
        let run: () -> Void
        let isOn: (() -> Bool)?
        let isEnabled: (() -> Bool)?
        let liveTitle: (() -> String)?
        let children: (() -> [NSMenuItem])?

        init(
            run: @escaping () -> Void,
            isOn: (() -> Bool)? = nil,
            isEnabled: (() -> Bool)? = nil,
            liveTitle: (() -> String)? = nil,
            children: (() -> [NSMenuItem])? = nil
        ) {
            self.run = run
            self.isOn = isOn
            self.isEnabled = isEnabled
            self.liveTitle = liveTitle
            self.children = children
        }

        func menuNeedsUpdate(_ menu: NSMenu) {
            guard let children else { return }
            menu.removeAllItems()
            let items = children()
            guard items.isEmpty == false else {
                let empty = NSMenuItem(title: MenuTarget.emptyTitle, action: nil, keyEquivalent: "")
                empty.isEnabled = false
                menu.addItem(empty)
                return
            }
            items.forEach(menu.addItem)
        }
    }

    @objc func runCommand(_ sender: NSMenuItem) {
        (sender.representedObject as? Action)?.run()
    }

    func validateMenuItem(_ menuItem: NSMenuItem) -> Bool {
        guard let action = menuItem.representedObject as? Action else { return true }
        if let isOn = action.isOn {
            menuItem.state = isOn() ? .on : .off
        }
        if let title = action.liveTitle?(), title != menuItem.title {
            menuItem.title = title
        }
        return action.isEnabled?() ?? true
    }

}
