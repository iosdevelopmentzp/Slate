import Foundation

enum NoteListGroup: Hashable, CaseIterable {
    case pinned
    case today
    case yesterday
    case thisWeek
    case earlier
    case notes

    var title: String {
        switch self {
        case .pinned: "Pinned"
        case .today: "Today"
        case .yesterday: "Yesterday"
        case .thisWeek: "This week"
        case .earlier: "Earlier"
        case .notes: "Notes"
        }
    }
}
