import Foundation

enum CaptureNotice: Equatable {
    case saved(folder: String)
    case failed
    case draftKept

    var text: String {
        switch self {
        case .saved(let folder): "Saved to \(folder)"
        case .failed: "The note was not saved. Try again, or see Activity in Settings."
        case .draftKept: "Draft kept"
        }
    }

    var icon: String {
        switch self {
        case .saved: "checkmark.circle.fill"
        case .failed: "exclamationmark.triangle.fill"
        case .draftKept: "doc.text"
        }
    }
}
