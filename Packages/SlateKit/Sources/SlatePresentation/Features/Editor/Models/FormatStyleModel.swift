import SlateEditor

struct FormatStyleModel: Identifiable, Equatable {
    let id: BlockKind
    let title: String
    let key: Character
    let isCurrent: Bool
}
