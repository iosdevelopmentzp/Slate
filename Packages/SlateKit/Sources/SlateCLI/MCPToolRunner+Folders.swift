import Foundation
import SlateDomain

extension MCPToolRunner {

    func listTrash() async throws -> String {
        let items = try await ports.trash.items()
            .filter(\.originalPath.isNote)
            .sorted { $0.trashedAt > $1.trashedAt }
        let formatter = ISO8601DateFormatter()
        return json(items.map { ["path": $0.originalPath.rawValue, "title": $0.originalPath.stem, "trashed": formatter.string(from: $0.trashedAt)] })
    }

    func restoreNote(_ arguments: MCPArguments) async throws -> String {
        let wanted = try arguments.required("path").trimmingCharacters(in: .whitespacesAndNewlines)
        let items = try await ports.trash.items().filter(\.originalPath.isNote)
        let matching = items.filter { $0.originalPath.rawValue.caseInsensitiveCompare(wanted) == .orderedSame }
        guard let item = matching.max(by: { $0.trashedAt < $1.trashedAt }) else { throw AgentError.notInTrash(wanted) }
        try await permissions().checkWrite(item.originalPath)
        await beforeWrite()
        let document = try await useCases.restore.execute(item)
        await afterWrite("restore_note", title: document.title, path: document.path)
        return json(["id": document.id.rawValue, "title": document.title, "path": document.path.rawValue, "hash": document.hash.rawValue])
    }
}
