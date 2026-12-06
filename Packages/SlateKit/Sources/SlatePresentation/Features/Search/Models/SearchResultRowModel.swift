import Foundation
import SlateDomain

struct SearchResultRowModel: Identifiable, Hashable {
    let id: NoteID
    let path: VaultPath
    let title: String
    let excerpt: String
    let date: String
    let words: [String]

    var resultID: SearchResultID {
        .note(id)
    }

    static let preview = SearchResultRowModel(
        id: NoteID(rawValue: "preview"),
        path: VaultPath(rawValue: "Notes/Trip to the coast.md"),
        title: "Trip to the coast",
        excerpt: "…book the room near the coast before the end of May…",
        date: "Friday",
        words: ["coast"]
    )
}
