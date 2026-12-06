import Foundation
import SlateDomain

extension CLIContainer {
    func note(_ raw: String) async throws -> VaultPath {
        try await refreshIndex()
        return try await lookup.notePath(id: raw)
    }

    func file(_ raw: String) throws -> VaultPath {
        try AgentPathPolicy.filePath(from: raw, root: root)
    }

    func trashedNote(_ raw: String) throws -> VaultPath {
        try AgentPathPolicy.notePath(from: raw, root: root)
    }
}
