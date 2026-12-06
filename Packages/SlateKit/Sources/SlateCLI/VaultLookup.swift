import Foundation
import SlateDomain

struct VaultLookup: Sendable {
    static let notePrefix = "slate://note/"

    let root: URL
    let ports: Ports

    func notePath(id raw: String) async throws -> VaultPath {
        let reference = Self.noteID(in: raw.trimmingCharacters(in: .whitespacesAndNewlines))
        if let summary = try await ports.index.summary(id: NoteID(rawValue: reference)) {
            return summary.path
        }
        if reference.lowercased().hasSuffix(".\(VaultPath.noteExtension)") {
            return try AgentPathPolicy.notePath(from: reference, root: root)
        }
        let titled = try await ports.index.summaries(space: nil).filter { $0.title.caseInsensitiveCompare(reference) == .orderedSame }
        guard titled.count < 2 else { throw CLIError.sameTitle(reference, titled.map(\.path.rawValue).sorted()) }
        guard let summary = titled.first else { throw AgentError.noteNotFound(raw) }
        return summary.path
    }

    static func noteID(in reference: String) -> String {
        if reference.hasPrefix(notePrefix) {
            return String(reference.dropFirst(notePrefix.count)).removingPercentEncoding ?? reference
        }
        if reference.hasPrefix("slate://"), let id = URLComponents(string: reference)?.queryItems?.first(where: { $0.name == "id" })?.value {
            return id
        }
        return reference
    }

    func folders() async throws -> [FolderPath] {
        let spaces = try await ports.config.spaces().spaces.map { FolderPath(space: $0.folder) }
        return (spaces + (try await ports.files.folders())).sorted { $0.rawValue.localizedStandardCompare($1.rawValue) == .orderedAscending }
    }

    func folder(_ raw: String) throws -> FolderPath {
        try AgentPathPolicy.folder(from: raw, root: root)
    }

    func existingFolder(_ raw: String) async throws -> FolderPath {
        let folder = try folder(raw)
        guard let found = try await folders().first(where: { StemPolicy.isSame($0.rawValue, folder.rawValue) }) else {
            throw AgentError.noFolder(raw)
        }
        return found
    }

    func resolvedFolder(_ raw: String) async throws -> (folder: FolderPath, exists: Bool) {
        if let found = try? await existingFolder(raw) {
            return (found, true)
        }
        return (try await knownCase(of: try folder(raw)), false)
    }

    func knownCase(of folder: FolderPath) async throws -> FolderPath {
        let known = try await folders()
        var parts = folder.components
        var rest: [String] = []
        while parts.isEmpty == false {
            let candidate = parts.joined(separator: "/")
            if let match = known.first(where: { StemPolicy.isSame($0.rawValue, candidate) }) {
                return FolderPath(rawValue: ([match.rawValue] + rest).joined(separator: "/"))
            }
            rest.insert(parts.removeLast(), at: 0)
        }
        return folder
    }
}
