import Foundation

package struct RenameSpaceUseCase: Sendable {
    let files: any VaultFileStore
    let config: any VaultConfigRepository
    let reindex: ReindexVaultUseCase
    let links: RewriteNoteLinksUseCase

    package func execute(_ space: SpaceName, to name: String) async throws -> SpaceName {
        try await executeWithLinks(space, to: name).value
    }

    package func executeWithLinks(_ space: SpaceName, to name: String) async throws -> MoveOutcome<SpaceName> {
        guard let target = SpaceNamePolicy.validated(name) else { throw VaultError.invalidName(name) }
        guard target != space else { return MoveOutcome(value: space) }
        var spaces = try await config.spaces()
        let caseOnly = StemPolicy.isSame(target.rawValue, space.rawValue)
        guard caseOnly || spaces.spaces.contains(where: { StemPolicy.isSame($0.folder.rawValue, target.rawValue) }) == false else {
            throw VaultError.alreadyExists(target.rawValue)
        }
        let folder = FolderPath(space: space)
        let notes = try await links.notes(in: folder)
        let linking = (try? await links.linkingNotes(to: notes)) ?? []
        try await files.moveFolder(from: folder, to: FolderPath(space: target))
        let report = await links.execute(NoteMoveMap(notes: notes, movedFrom: folder, to: FolderPath(space: target)), linking: linking)
        spaces.spaces = spaces.spaces.map { entry in
            guard entry.folder == space else { return entry }
            return entry.renamed(to: target)
        }
        if spaces.captureSpace == space { spaces.captureSpace = target }
        if spaces.archiveSpace == space { spaces.archiveSpace = target }
        if spaces.dailySpace == space { spaces.dailySpace = target }
        try await config.saveSpaces(spaces)
        _ = try await reindex.execute(.all)
        return MoveOutcome(value: target, links: report)
    }
}
