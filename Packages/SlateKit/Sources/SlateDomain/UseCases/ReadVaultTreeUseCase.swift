import Foundation

package struct ReadVaultTreeUseCase: Sendable {
    let files: any VaultFileStore
    let config: any VaultConfigRepository
    let trash: any TrashRepository
    let links: RewriteNoteLinksUseCase

    package func execute() async throws -> VaultTree {
        VaultTree(
            spaces: try await config.spaces(),
            subfolders: try await files.folders(),
            notes: try await files.enumerate().map(\.path).filter(\.isNote),
            files: try await files.enumerateFiles().map(\.path),
            trashed: try await trash.items().map(\.originalPath).filter(\.isNote)
        )
    }

    package func execute(for plan: VaultEditPlan) async throws -> VaultTree {
        var tree = try await execute()
        let moved = VaultEditPlanner.movedNotes(by: plan, in: tree)
        let pinned = VaultEditPlanner.pinnedNotes(by: plan, in: tree)
        guard moved.isEmpty == false || pinned.isEmpty == false else { return tree }
        let linking = moved.isEmpty ? [] : (try? await links.linkingNotes(to: moved)) ?? []
        for path in moved + linking + pinned where tree.noteTexts[path] == nil {
            guard let contents = try? await files.read(path) else { continue }
            tree.noteTexts[path] = String(decoding: contents.data, as: UTF8.self)
        }
        return tree
    }
}
