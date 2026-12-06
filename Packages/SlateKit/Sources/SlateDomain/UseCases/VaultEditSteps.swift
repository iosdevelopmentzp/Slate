import Foundation

package struct VaultEditSteps: Sendable {
    let files: any VaultFileStore
    let config: any VaultConfigRepository
    let trash: any TrashRepository
    let createSpace: CreateSpaceUseCase
    let createFolder: CreateFolderUseCase
    let renameSpace: RenameSpaceUseCase
    let renameFolder: RenameFolderUseCase
    let moveFolder: MoveFolderUseCase
    let deleteSpace: DeleteSpaceUseCase
    let deleteFolder: DeleteFolderUseCase
    let setLook: SetSpaceLookUseCase
    let reorder: ReorderSpaceUseCase
    let moveNote: MoveNoteUseCase
    let renameNote: RenameNoteUseCase
    let trashNote: TrashNoteUseCase
    let restoreNote: RestoreNoteUseCase
    let updateHeader: UpdateHeaderUseCase
    let moveFile: MoveFileUseCase

    func run(_ edit: VaultEdit) async throws -> [VaultPath]? {
        switch edit {
        case .folderNew(let folder):
            try await makeFolder(folder)
        case .folderRename(let folder, let name):
            if folder.isSpace {
                return try await renameSpace.executeWithLinks(folder.space, to: name).links.rewritten
            }
            return try await renameFolder.executeWithLinks(folder, to: name).links.rewritten
        case .folderMove(let folder, let parent):
            return try await moveFolder.executeWithLinks(folder, into: parent)?.links.rewritten
        case .folderDelete(let folder):
            if folder.isSpace {
                _ = try await deleteSpace.execute(folder.space)
            } else {
                _ = try await deleteFolder.execute(folder)
            }
        case .folderLook(let folder, let color, let icon):
            _ = try await setLook.execute(folder.space, color: color, icon: icon)
        case .folderOrder(let folder, let place):
            _ = try await reorder.execute(folder.space, to: place)
        case .noteMove(let path, let folder):
            return try await moveNote.executeWithLinks(path, toFolder: folder).links.rewritten
        case .noteRename(let path, let title):
            let document = try NoteCodec.decode(try await files.read(path))
            return try await renameNote.execute(document, title: title, body: document.body).rewritten
        case .noteTrash(let path):
            _ = try await trashNote.execute(path)
        case .noteRestore(let path):
            try await restore(path)
        case .notePin(let path, let pinned):
            _ = try await updateHeader.execute(path) { $0.pinned = pinned }
        case .fileMove(let path, let folder):
            _ = try await moveFile.execute(path, toFolder: folder)
        case .fileRename(let path, let name):
            _ = try await moveFile.execute(path, name: name)
        case .fileTrash(let path):
            _ = try await files.trashFile(path)
        }
        return nil
    }

    private func makeFolder(_ folder: FolderPath) async throws {
        let spaces = try await config.spaces()
        let subfolders = Set(try await files.folders())
        var parent: FolderPath?
        for component in folder.components {
            let next = parent?.appending(component) ?? FolderPath(rawValue: component)
            if let parent {
                if subfolders.contains(next) == false {
                    _ = try await createFolder.execute(name: component, in: parent)
                }
            } else if spaces.space(next.space) == nil {
                _ = try await createSpace.execute(name: component)
            }
            parent = next
        }
    }

    private func restore(_ original: VaultPath) async throws {
        let items = try await trash.items().filter { $0.originalPath == original }
        guard let item = items.max(by: { $0.trashedAt < $1.trashedAt }) else { throw VaultEditError.notInTrash(original.rawValue) }
        _ = try await restoreNote.execute(item)
    }
}
