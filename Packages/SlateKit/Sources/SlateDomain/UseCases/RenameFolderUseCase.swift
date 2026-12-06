import Foundation

package struct RenameFolderUseCase: Sendable {
    let files: any VaultFileStore
    let reindex: ReindexVaultUseCase
    let links: RewriteNoteLinksUseCase

    package func execute(_ folder: FolderPath, to name: String) async throws -> FolderPath {
        try await executeWithLinks(folder, to: name).value
    }

    package func executeWithLinks(_ folder: FolderPath, to name: String) async throws -> MoveOutcome<FolderPath> {
        guard let parent = folder.parent else { throw VaultError.invalidName(name) }
        guard let valid = SpaceNamePolicy.validated(name) else { throw VaultError.invalidName(name) }
        let target = parent.appending(valid.rawValue)
        guard target != folder else { return MoveOutcome(value: folder) }
        let caseOnly = StemPolicy.isSame(target.name, folder.name)
        let siblings = try await files.folders().filter { $0.parent == parent && $0 != folder }
        guard caseOnly || siblings.contains(where: { StemPolicy.isSame($0.name, target.name) }) == false else {
            throw VaultError.alreadyExists(target.name)
        }
        let notes = try await links.notes(in: folder)
        let linking = (try? await links.linkingNotes(to: notes)) ?? []
        try await files.moveFolder(from: folder, to: target)
        let report = await links.execute(NoteMoveMap(notes: notes, movedFrom: folder, to: target), linking: linking)
        _ = try await reindex.execute(.all)
        return MoveOutcome(value: target, links: report)
    }
}
