import Foundation
import SlateDomain

struct NoteRowModel: Identifiable, Hashable {
    let id: NoteID
    let path: VaultPath
    let title: String
    let preview: String
    let date: String
    let isPinned: Bool
    var changedByAgent = false

    static let preview = NoteRowModel(
        id: NoteID(rawValue: "preview"),
        path: VaultPath(rawValue: "Notes/Plan for the week.md"),
        title: "Plan for the week",
        preview: "Finish the draft, call the bank, and book the train for Friday.",
        date: "09:41",
        isPinned: true
    )
}
