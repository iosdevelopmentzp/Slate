import Foundation

package enum VaultEdit: Hashable, Sendable {
    case folderNew(FolderPath)
    case folderRename(FolderPath, name: String)
    case folderMove(FolderPath, into: FolderPath?)
    case folderDelete(FolderPath)
    case folderLook(FolderPath, color: SpaceColor?, icon: String?)
    case folderOrder(FolderPath, place: SpacePlace)
    case noteMove(VaultPath, to: FolderPath)
    case noteRename(VaultPath, title: String)
    case noteTrash(VaultPath)
    case noteRestore(VaultPath)
    case notePin(VaultPath, pinned: Bool)
    case fileMove(VaultPath, to: FolderPath)
    case fileRename(VaultPath, name: String)
    case fileTrash(VaultPath)

    package var kind: String {
        switch self {
        case .folderNew: "folder.new"
        case .folderRename: "folder.rename"
        case .folderMove: "folder.move"
        case .folderDelete: "folder.delete"
        case .folderLook: "folder.look"
        case .folderOrder: "folder.order"
        case .noteMove: "note.move"
        case .noteRename: "note.rename"
        case .noteTrash: "note.trash"
        case .noteRestore: "note.restore"
        case .notePin: "note.pin"
        case .fileMove: "file.move"
        case .fileRename: "file.rename"
        case .fileTrash: "file.trash"
        }
    }

    package var subject: String {
        switch self {
        case .folderNew(let folder), .folderRename(let folder, _), .folderMove(let folder, _), .folderDelete(let folder),
             .folderLook(let folder, _, _), .folderOrder(let folder, _):
            folder.rawValue
        case .noteMove(let path, _), .noteRename(let path, _), .noteTrash(let path), .noteRestore(let path), .notePin(let path, _),
             .fileMove(let path, _), .fileRename(let path, _), .fileTrash(let path):
            path.rawValue
        }
    }
}
