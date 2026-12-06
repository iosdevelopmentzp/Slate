import Foundation

package struct MoveNoteUseCase: Sendable {
    let files: any VaultFileStore
    let index: any SearchIndex
    let builder: any IndexedNoteBuilding
    let links: RewriteNoteLinksUseCase

    package func execute(_ path: VaultPath, to space: SpaceName) async throws -> VaultPath {
        try await execute(path, toFolder: FolderPath(space: space))
    }

    package func execute(_ path: VaultPath, toFolder folder: FolderPath, stem: String? = nil) async throws -> VaultPath {
        try await executeWithLinks(path, toFolder: folder, stem: stem).value
    }

    package func executeWithLinks(_ path: VaultPath, toFolder folder: FolderPath, stem: String? = nil) async throws -> MoveOutcome<VaultPath> {
        guard path.folder != folder.rawValue else { return MoveOutcome(value: path) }
        let stems = try await NoteStems.stems(inFolder: folder.rawValue, files: files)
        let target = VaultPath(folder: folder, stem: StemPolicy.unique(stem ?? path.stem, among: stems))
        let linking = (try? await links.linkingNotes(to: [path])) ?? []
        try await files.move(from: path, to: target)
        try await index.remove(path: path)
        let report = await links.execute(NoteMoveMap(from: path, to: target), linking: linking)
        try await reindex(target)
        for other in report.rewritten where other != target {
            try? await reindex(other)
        }
        return MoveOutcome(value: target, links: report)
    }

    private func reindex(_ path: VaultPath) async throws {
        let document = try NoteCodec.decode(try await files.read(path))
        try await index.upsert(builder.build(document))
    }
}
