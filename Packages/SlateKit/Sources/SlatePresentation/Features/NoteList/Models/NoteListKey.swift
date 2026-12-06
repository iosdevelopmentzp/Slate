import Foundation
import SlateDomain

struct NoteListKey: Equatable {
    let summariesVersion: Int
    let source: ListSource
    let sort: NoteSort
    let filter: String
    let day: Date

    func keepsPlace(of other: NoteListKey) -> Bool {
        source == other.source && filter == other.filter && day == other.day
    }
}
