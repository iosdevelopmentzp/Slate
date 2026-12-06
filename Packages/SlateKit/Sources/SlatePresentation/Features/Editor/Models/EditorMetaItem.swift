import SlateDomain
import SlateUI

enum EditorMetaItem: Hashable, Identifiable {
    case status(NoteStatus, TagModel)
    case ticket(String)
    case branch(String)
    case links(String)
    case edited(String)
    case headerLines(String)

    var id: String {
        switch self {
        case .status: "status"
        case .ticket: "ticket"
        case .branch: "branch"
        case .links: "links"
        case .edited: "edited"
        case .headerLines: "headerLines"
        }
    }
}
