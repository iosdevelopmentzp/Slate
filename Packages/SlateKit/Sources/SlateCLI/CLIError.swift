import Foundation

enum CLIError: LocalizedError, Equatable {
    case noVault
    case notFound(String)
    case nothingToDo(String)
    case sameTitle(String, [String])

    var errorDescription: String? {
        switch self {
        case .noVault:
            "No notes folder. Open Slate once, or pass --vault <folder> or set SLATE_VAULT."
        case .notFound(let what):
            "No note matches \(what)."
        case .nothingToDo(let hint):
            hint
        case .sameTitle(let title, let paths):
            "More than one note has the title \(title): \(paths.joined(separator: ", ")). Use the path or the id of one."
        }
    }
}
