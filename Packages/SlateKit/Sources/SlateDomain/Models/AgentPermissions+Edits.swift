import Foundation

extension AgentPermissions {
    package func check(_ edit: VaultEdit, defaultFolder: SpaceName) throws {
        switch edit {
        case .folderNew(let folder):
            try checkFolder(folder)
        case .folderRename(let folder, let name):
            try checkFolder(folder)
            try checkFolder(folder.parent?.appending(name) ?? FolderPath(rawValue: name))
        case .folderMove(let folder, let parent):
            try checkFolder(folder)
            try checkFolder(parent?.appending(folder.name) ?? FolderPath(rawValue: folder.name))
        case .folderDelete(let folder):
            guard allowTrash else { throw AgentError.trashNotAllowed }
            try checkFolder(folder)
            try checkFolder(folder.parent ?? FolderPath(space: defaultFolder))
        case .folderLook(let folder, _, _), .folderOrder(let folder, _):
            try checkFolder(folder)
        case .noteMove(let path, let folder), .fileMove(let path, let folder):
            try checkWrite(path)
            try checkFolder(folder)
        case .noteRename(let path, _), .noteRestore(let path), .notePin(let path, _), .fileRename(let path, _):
            try checkWrite(path)
        case .noteTrash(let path), .fileTrash(let path):
            try checkTrash(path)
        }
    }

    private func checkFolder(_ folder: FolderPath) throws {
        guard canWrite(in: folder) else { throw AgentError.folderNotAllowed(folder.rawValue, allowed: writableFolders) }
    }
}
