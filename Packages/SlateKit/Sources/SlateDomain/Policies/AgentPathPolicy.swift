import Foundation

package enum AgentPathPolicy {
    package static func trimmed(_ raw: String) -> String {
        raw.trimmingCharacters(in: .whitespacesAndNewlines).trimmingCharacters(in: CharacterSet(charactersIn: "/"))
    }

    package static func isProtected(_ components: [String]) -> Bool {
        components.contains { $0.hasPrefix(".") || $0.hasPrefix("_") }
    }

    package static func notePath(from raw: String, root: URL) throws -> VaultPath {
        guard let relative = relative(raw, root: root) else { throw AgentError.outsideNotes(raw) }
        let components = relative.split(separator: "/", omittingEmptySubsequences: false).map(String.init)
        guard components.count > 1,
              components.allSatisfy({ $0.isEmpty == false && $0 != ".." && $0 != "." }),
              isProtected(components) == false,
              relative.hasSuffix(".\(VaultPath.noteExtension)")
        else { throw AgentError.outsideNotes(raw) }
        return VaultPath(rawValue: relative)
    }

    package static func filePath(from raw: String, root: URL) throws -> VaultPath {
        guard let relative = relative(raw, root: root) else { throw AgentError.outsideFiles(raw) }
        let components = relative.split(separator: "/", omittingEmptySubsequences: false).map(String.init)
        guard components.count > 1,
              components.allSatisfy({ $0.isEmpty == false && $0 != ".." && $0 != "." }),
              isProtected(components) == false
        else { throw AgentError.outsideFiles(raw) }
        let path = VaultPath(rawValue: relative)
        guard path.isNote == false else { throw AgentError.isNote(relative) }
        return path
    }

    package static func fileTarget(folder: String, name: String?) -> (folder: String, name: String?) {
        guard let name, name.contains("/") else { return (folder, name) }
        let parts = name.split(separator: "/").map(String.init)
        guard let last = parts.last else { return (folder, nil) }
        let base = trimmed(folder)
        let inner = parts.dropLast().joined(separator: "/")
        return (inner.isEmpty ? base : "\(base)/\(inner)", last)
    }

    package static func folder(from raw: String) throws -> FolderPath {
        let relative = trimmed(raw)
        let components = relative.split(separator: "/", omittingEmptySubsequences: false).map(String.init)
        guard relative.isEmpty == false,
              components.allSatisfy({ $0.isEmpty == false && $0 != ".." && $0 != "." }),
              isProtected(components) == false
        else { throw AgentError.badFolder(raw) }
        return FolderPath(rawValue: relative)
    }

    package static func folder(from raw: String, root: URL) throws -> FolderPath {
        let text = raw.trimmingCharacters(in: .whitespacesAndNewlines)
        if let link = URL(string: text), link.scheme?.lowercased() == URLCommandParser.scheme {
            guard case .openFolder(let folder)? = URLCommandParser.parse(link) else { throw AgentError.badFolder(raw) }
            return folder
        }
        let inside = relative(text, root: root)
        let isRoot = (text.hasPrefix("/") || text.hasPrefix("~")) && inside == nil && URL(fileURLWithPath: (text as NSString).expandingTildeInPath).standardizedFileURL.path == root.standardizedFileURL.path
        guard isRoot == false, let folder = try? folder(from: inside ?? text) else {
            throw AgentError.badFolder(raw)
        }
        return folder
    }

    private static func relative(_ raw: String, root: URL) -> String? {
        let text = raw.trimmingCharacters(in: .whitespacesAndNewlines)
        guard text.hasPrefix("/") || text.hasPrefix("~") else { return text }
        let absolute = URL(fileURLWithPath: (text as NSString).expandingTildeInPath).standardizedFileURL.path
        let base = root.standardizedFileURL.path
        guard absolute.hasPrefix(base + "/") else { return nil }
        return String(absolute.dropFirst(base.count + 1))
    }
}
