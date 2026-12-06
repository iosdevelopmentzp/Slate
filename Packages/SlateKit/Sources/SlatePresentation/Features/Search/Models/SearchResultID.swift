import Foundation
import SlateDomain

enum SearchResultID: Hashable {
    case note(NoteID)
    case file(VaultPath)
}
