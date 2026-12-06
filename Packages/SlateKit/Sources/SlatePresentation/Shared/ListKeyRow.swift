import Foundation
import SlateDomain

enum ListKeyRow: Hashable {
    case folder(FolderPath)
    case note(NoteID)
    case file(VaultPath)
    case trash(VaultPath)

    var staysOnKeys: Bool {
        switch self {
        case .folder, .trash: true
        case .note, .file: false
        }
    }
}
