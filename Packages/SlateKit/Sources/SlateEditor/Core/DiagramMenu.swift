import AppKit

enum DiagramMenu {
    static let entries: [(String, AttachmentAction)] = [
        ("Quick Look", .quickLook),
        ("Open", .open),
        ("Copy Image", .copyImage),
        ("Save to Downloads", .saveToDownloads),
    ]

    static func menu(location: Int, target: AnyObject, action: Selector) -> NSMenu {
        let menu = NSMenu()
        for (title, choice) in entries {
            let item = NSMenuItem(title: title, action: action, keyEquivalent: "")
            item.representedObject = DiagramMenuChoice(location: location, action: choice)
            item.target = target
            menu.addItem(item)
        }
        return menu
    }
}
