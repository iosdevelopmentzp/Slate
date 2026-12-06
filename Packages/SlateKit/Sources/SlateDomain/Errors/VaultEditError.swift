import Foundation

package enum VaultEditError: LocalizedError, Hashable, Sendable {
    case noFolder(String)
    case noNote(String)
    case noFile(String)
    case notInTrash(String)
    case folderExists(String)
    case nameTaken(String, in: String)
    case alreadyThere(String)
    case intoItself(String)
    case subFolderLook(String)
    case nothingToLook
    case unknownColor(String)
    case unknownIcon(String)
    case otherGroup(String, String)
    case sameFolder(String)
    case fileIsNote(String)
    case notANote(String)
    case emptyTitle
    case badFileName(String)
    case notEmpty(String)
    case trashedFileStays
    case trashedFilesStay(Int)
    case projectStays

    package var errorDescription: String? {
        switch self {
        case .noFolder(let folder):
            "There is no folder \(folder). See the folders with slate folder list."
        case .noNote(let note):
            "There is no note \(note)."
        case .noFile(let file):
            "There is no file \(file) that is not a note."
        case .notInTrash(let path):
            "No note in the Trash was at \(path)."
        case .folderExists(let folder):
            "The folder \(folder) already exists."
        case .nameTaken(let name, let folder):
            "\(folder) already has \(name). Choose another name."
        case .alreadyThere(let folder):
            "\(folder) is already there, so nothing moves."
        case .intoItself(let folder):
            "\(folder) cannot move into itself or into one of its sub-folders."
        case .subFolderLook(let folder):
            "Only top-level folders have a colour, an icon and a place in the sidebar. \(folder) is a sub-folder."
        case .nothingToLook:
            "Pass a colour, an icon or both."
        case .unknownColor(let color):
            "\(color) is not a colour of Slate. Colours: \(SpaceColor.allCases.map(\.rawValue).joined(separator: ", "))."
        case .unknownIcon(let icon):
            "\(icon) is not an icon of Slate. Icons: \(SpaceIcon.allCases.map(\.name).joined(separator: ", ")), or their symbols, like star.fill."
        case .otherGroup(let folder, let other):
            "\(folder) and \(other) are in different groups of the sidebar: one is a project. Order folders among folders and projects among projects."
        case .sameFolder(let folder):
            "\(folder) cannot be placed next to itself."
        case .fileIsNote(let name):
            "\(name) would be a note. A file that is not a note cannot get the .md extension."
        case .notANote(let path):
            "\(path) is a note. Use the note commands for notes."
        case .emptyTitle:
            "A title cannot be empty."
        case .badFileName(let name):
            "\"\(name)\" cannot be a file name. It cannot be empty or start with a dot."
        case .notEmpty(let folder):
            "\(folder) holds notes or files now, so it stays."
        case .trashedFileStays:
            "Undo cannot bring it back from the macOS Trash."
        case .trashedFilesStay(let count):
            count == 1 ? "Undo cannot bring back its file from the macOS Trash." : "Undo cannot bring back its \(count) files from the macOS Trash."
        case .projectStays:
            "Undo brings back the folder and its notes, not its project settings."
        }
    }
}
