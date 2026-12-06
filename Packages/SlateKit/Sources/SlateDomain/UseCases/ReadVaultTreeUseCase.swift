import Foundation

package struct ReadVaultTreeUseCase: Sendable {
    let files: any VaultFileStore
    let config: any VaultConfigRepository
    let trash: any TrashRepository

    package func execute() async throws -> VaultTree {
        VaultTree(
            spaces: try await config.spaces(),
            subfolders: try await files.folders(),
            notes: try await files.enumerate().map(\.path).filter(\.isNote),
            files: try await files.enumerateFiles().map(\.path),
            trashed: try await trash.items().map(\.originalPath).filter(\.isNote)
        )
    }
}
