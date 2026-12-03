import Foundation

enum LocationItem: Identifiable, Equatable {
    case folder(LocationSegment)
    case more([LocationSegment])

    var id: String {
        switch self {
        case .folder(let segment): segment.id
        case .more(let hidden): "more:" + hidden.map(\.id).joined(separator: "|")
        }
    }
}
