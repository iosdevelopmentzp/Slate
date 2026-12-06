import AppKit

enum FileMenu {
    static let entries: [(String, AttachmentAction)] = [
        ("Quick Look", .quickLook),
        ("Open", .open),
        ("Show in Finder", .reveal),
        ("Save to Downloads", .saveToDownloads),
    ]

    static func items(path: String, target: AnyObject, action: Selector) -> [NSMenuItem] {
        entries.map { title, choice in
            let item = NSMenuItem(title: title, action: action, keyEquivalent: "")
            item.representedObject = ImageMenuChoice(path: path, action: choice)
            item.target = target
            return item
        }
    }
}
