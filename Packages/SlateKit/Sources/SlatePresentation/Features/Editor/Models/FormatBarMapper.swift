import AppKit
import SlateEditor

enum FormatBarMapper {
    static let styleKinds: [BlockKind] = [.title, .heading, .subheading, .body, .monospaced]

    static func styleName(for state: EditorStyleState) -> String {
        switch state.kind {
        case .title: "Title"
        case .heading: "Heading"
        case .subheading: "Subheading"
        case .monospaced, .raw: "Code Block"
        case .checklist: "Checklist"
        case .bullet: "Bulleted List"
        case .numbered: "Numbered List"
        case .quote: "Quote"
        case .image: "Image"
        case .file: "File"
        case .divider: "Divider"
        case .table: "Table"
        case .body: "Body"
        }
    }

    static func styles(for state: EditorStyleState) -> [FormatStyleModel] {
        styleKinds.map { kind in
            FormatStyleModel(id: kind, title: title(for: kind), key: key(for: kind), isCurrent: state.kind == kind)
        }
    }

    static func textButtons(for state: EditorStyleState) -> [FormatButtonModel] {
        [
            inline(.bold, id: "bold", image: "bold", title: "Bold", shortcut: "⌘B", state: state),
            inline(.italic, id: "italic", image: "italic", title: "Italic", shortcut: "⌘I", state: state),
            inline(.strikethrough, id: "strikethrough", image: "strikethrough", title: "Strikethrough", shortcut: "⇧⌘X", state: state),
        ]
    }

    static func highlightChoices(for state: EditorStyleState) -> [FormatColorModel] {
        HighlightColor.allCases.map { color in
            FormatColorModel(id: "highlight-\(color.rawValue)", title: color.title, swatch: color.swatch, command: .highlight(color), isCurrent: state.highlight == color, key: color == .yellow ? "e" : nil)
        } + [FormatColorModel(id: "highlight-none", title: "Remove Highlight", swatch: nil, command: .highlight(nil), isCurrent: false, key: nil)]
    }

    static func textColorChoices(for state: EditorStyleState) -> [FormatColorModel] {
        TextColor.allCases.map { color in
            FormatColorModel(id: "text-\(color.rawValue)", title: color.title, swatch: color.swatch, command: .textColor(color), isCurrent: state.textColor == color, key: nil)
        } + [FormatColorModel(id: "text-none", title: "Default Colour", swatch: nil, command: .textColor(nil), isCurrent: false, key: nil)]
    }

    static func colorBarTint(for state: EditorStyleState) -> NSColor {
        state.highlight?.swatch ?? state.textColor?.swatch ?? HighlightColor.yellow.swatch
    }

    static func blockButtons(for state: EditorStyleState) -> [FormatButtonModel] {
        listButtons(for: state) + insertButtons(for: state)
    }

    static func listButtons(for state: EditorStyleState) -> [FormatButtonModel] {
        [
            block(.checklist, id: "checklist", image: "checklist", title: "Checklist", shortcut: "⇧⌘L", state: state),
            block(.bullet, id: "bulleted", image: "list.bullet", title: "Bulleted List", shortcut: "⇧⌘7", state: state),
            block(.numbered, id: "numbered", image: "list.number", title: "Numbered List", shortcut: "⇧⌘9", state: state),
            FormatButtonModel(id: "quote", systemImage: "text.quote", title: "Quote", shortcut: "⌘'", command: .quote, isActive: state.kind == .quote, isEnabled: state.canFormatText),
            FormatButtonModel(id: "code", systemImage: "chevron.left.forwardslash.chevron.right", title: "Code Block", shortcut: "⇧⌘M", command: .list(.monospaced), isActive: state.kind == .monospaced, isEnabled: state.canFormatText || state.kind == .monospaced),
        ]
    }

    static func insertButtons(for state: EditorStyleState) -> [FormatButtonModel] {
        [
            FormatButtonModel(id: "link", systemImage: "link", title: "Link", shortcut: "⌘K", command: .link, isActive: state.isLink, isEnabled: state.canFormatInline),
            FormatButtonModel(id: "image", systemImage: "photo", title: "Image", shortcut: "⇧⌘I", command: .image, isActive: false, isEnabled: true),
            FormatButtonModel(id: "file", systemImage: "paperclip", title: "Attach File", shortcut: "⇧⌘A", command: .file, isActive: false, isEnabled: true),
            FormatButtonModel(id: "table", systemImage: "tablecells", title: "Table", shortcut: "⌥⌘T", command: .table, isActive: state.kind == .table, isEnabled: true),
        ]
    }

    static func moreButtons(for state: EditorStyleState) -> [FormatButtonModel] {
        [
            FormatButtonModel(id: "divider", systemImage: "minus", title: "Divider", shortcut: nil, command: .divider, isActive: false, isEnabled: true),
            FormatButtonModel(id: "screenshot", systemImage: "camera.viewfinder", title: "Screenshot", shortcut: "⇧⌘S", command: .screenshot, isActive: false, isEnabled: true),
            FormatButtonModel(id: "formatJSON", systemImage: "curlybraces", title: "Format JSON", shortcut: "⌥⇧⌘J", command: .formatJSON, isActive: false, isEnabled: true),
        ]
    }

    static func foldedGroups(_ fold: FormatBarFold, for state: EditorStyleState) -> [[FormatButtonModel]] {
        var groups: [[FormatButtonModel]] = []
        if fold.showsText == false { groups.append(textButtons(for: state)) }
        if fold.showsLists == false { groups.append(listButtons(for: state)) }
        if fold.showsInserts == false { groups.append(insertButtons(for: state)) }
        if fold.showsMore == false { groups.append(moreButtons(for: state)) }
        return groups
    }

    private static func title(for kind: BlockKind) -> String {
        styleName(for: EditorStyleState(kind: kind))
    }

    private static func key(for kind: BlockKind) -> Character {
        switch kind {
        case .title: "t"
        case .heading: "h"
        case .subheading: "j"
        case .monospaced: "m"
        default: "b"
        }
    }

    private static func inline(_ style: InlineStyle, id: String, image: String, title: String, shortcut: String, state: EditorStyleState) -> FormatButtonModel {
        FormatButtonModel(id: id, systemImage: image, title: title, shortcut: shortcut, command: .inline(style), isActive: state.inline.contains(style), isEnabled: state.canFormatInline)
    }

    private static func block(_ kind: BlockKind, id: String, image: String, title: String, shortcut: String, state: EditorStyleState) -> FormatButtonModel {
        FormatButtonModel(id: id, systemImage: image, title: title, shortcut: shortcut, command: .list(kind), isActive: state.kind == kind, isEnabled: state.canFormatText)
    }
}
