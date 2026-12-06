import Foundation

package struct MoveFolderUseCase: Sendable {
    let files: any VaultFileStore
    let config: any VaultConfigRepository
    let reindex: ReindexVaultUseCase
    let links: RewriteNoteLinksUseCase

    package func execute(_ folder: FolderPath, into parent: FolderPath?) async throws -> FolderMove? {
        try await move(folder, into: parent, restoring: nil)?.value
    }

    package func executeWithLinks(_ folder: FolderPath, into parent: FolderPath?) async throws -> MoveOutcome<FolderMove>? {
        try await move(folder, into: parent, restoring: nil)
    }

    package func undo(_ done: FolderMove) async throws {
        let restoring = done.space.map { ($0, done.position ?? Int.max) }
        _ = try await move(done.to, into: done.from.parent, restoring: restoring)
    }

    private func move(_ folder: FolderPath, into parent: FolderPath?, restoring: (Space, Int)?) async throws -> MoveOutcome<FolderMove>? {
        guard let target = FolderMovePolicy.target(of: folder, into: parent) else { return nil }
        var spaces = try await config.spaces()
        var removed: (space: Space, position: Int)?
        if folder.isSpace {
            let name = folder.space
            guard name != spaces.captureSpace else { throw VaultError.defaultFolderMove(name.rawValue) }
            if let index = spaces.spaces.firstIndex(where: { $0.folder == name }) {
                guard spaces.spaces[index].isProject == false else { throw VaultError.projectMove(name.rawValue) }
                removed = (spaces.spaces[index], index)
            }
        }
        if target.isSpace {
            guard SpaceNamePolicy.validated(target.name) != nil else { throw VaultError.invalidName(target.name) }
            guard spaces.spaces.contains(where: { StemPolicy.isSame($0.folder.rawValue, target.name) }) == false else {
                throw VaultError.alreadyExists(target.name)
            }
        } else {
            let siblings = try await files.folders().filter { $0.parent == parent }
            guard siblings.contains(where: { StemPolicy.isSame($0.name, target.name) }) == false else {
                throw VaultError.alreadyExists(target.name)
            }
        }
        let notes = try await links.notes(in: folder)
        let linking = (try? await links.linkingNotes(to: notes)) ?? []
        try await files.moveFolder(from: folder, to: target)
        let report = await links.execute(NoteMoveMap(notes: notes, movedFrom: folder, to: target), linking: linking)
        if let removed {
            spaces.spaces.remove(at: removed.position)
            if spaces.archiveSpace == removed.space.folder { spaces.archiveSpace = spaces.captureSpace }
        }
        if target.isSpace {
            let entry = restoring.map { $0.0.renamed(to: target.space) } ?? Space(folder: target.space, icon: "folder.fill", defaultType: NoteType.defaultName)
            spaces.spaces.insert(entry, at: min(restoring?.1 ?? spaces.spaces.count, spaces.spaces.count))
        }
        if removed != nil || target.isSpace {
            try await config.saveSpaces(spaces)
        }
        _ = try await reindex.execute(.all)
        let done = FolderMove(from: folder, to: target, space: removed?.space, position: removed?.position)
        return MoveOutcome(value: done, links: report)
    }
}
