import SlateEditor

struct FormatButtonModel: Identifiable, Equatable {
    let id: String
    let systemImage: String
    let title: String
    let shortcut: String?
    let command: EditorCommand
    let isActive: Bool
    let isEnabled: Bool

    var hint: String {
        guard let shortcut else { return title }
        return "\(title) (\(shortcut))"
    }

    static let preview = FormatButtonModel(id: "bold", systemImage: "bold", title: "Bold", shortcut: "⌘B", command: .inline(.bold), isActive: true, isEnabled: true)
}
