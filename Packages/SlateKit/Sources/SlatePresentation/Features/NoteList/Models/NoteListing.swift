import Foundation
import SlateDomain

struct NoteListing {
    var key: NoteListKey?
    var notes: [NoteSummary] = []
    var sections: [NoteListSection] = []
    var orderVersion = 0
}
