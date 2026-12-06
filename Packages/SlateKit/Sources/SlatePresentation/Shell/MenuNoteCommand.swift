import Foundation

enum MenuNoteCommand: CaseIterable, Identifiable {
    case pin
    case moveTo
    case duplicate
    case showInFinder
    case copyPath
    case copyLink
    case versions
    case findInNote
    case exportPDF
    case exportHTML
    case moveToTrash

    static let noteMenu = allCases
    static let cardMenu = allCases.filter(\.isOnCard)

    var id: Self { self }

    func title(isPinned: Bool) -> String {
        switch self {
        case .pin: isPinned ? "Unpin" : "Pin"
        case .moveTo: "Move to"
        case .duplicate: "Duplicate"
        case .showInFinder: "Show in Finder"
        case .copyPath: "Copy Path"
        case .copyLink: "Copy Link"
        case .versions: "Versions"
        case .findInNote: "Find in Note"
        case .exportPDF: "Export as PDF"
        case .exportHTML: "Export as HTML"
        case .moveToTrash: "Move to Trash"
        }
    }

    func systemImage(isPinned: Bool) -> String {
        switch self {
        case .pin: isPinned ? "pin.slash" : "pin"
        case .moveTo: "folder"
        case .duplicate: "plus.square.on.square"
        case .showInFinder: "arrow.up.forward.square"
        case .copyPath: "doc.on.doc"
        case .copyLink: "link"
        case .versions: "clock.arrow.circlepath"
        case .findInNote: "text.magnifyingglass"
        case .exportPDF, .exportHTML: "square.and.arrow.up"
        case .moveToTrash: "trash"
        }
    }

    var startsGroup: Bool {
        switch self {
        case .showInFinder, .versions, .exportPDF, .moveToTrash: true
        default: false
        }
    }

    var isOnCard: Bool {
        switch self {
        case .versions, .findInNote, .exportPDF, .exportHTML: false
        default: true
        }
    }
}
