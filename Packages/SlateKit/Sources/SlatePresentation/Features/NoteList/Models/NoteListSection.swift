import Foundation
import SlateDomain

struct NoteListSection: Identifiable, Equatable {
    let id: NoteListGroup
    var notes: [NoteSummary]

    var title: String {
        id.title
    }
}
