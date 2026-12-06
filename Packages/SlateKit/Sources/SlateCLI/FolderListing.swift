import Foundation
import SlateDomain

enum FolderListing {
    static func objects(_ tree: VaultTree) -> [[String: Any]] {
        tree.folders.sorted { $0.rawValue.localizedStandardCompare($1.rawValue) == .orderedAscending }.map { object($0, in: tree) }
    }

    static func object(_ folder: FolderPath, in tree: VaultTree) -> [String: Any] {
        let space = tree.space(folder)
        var object: [String: Any] = [
            "path": folder.rawValue,
            "notes": tree.noteCount(in: folder),
            "project": space?.isProject ?? false,
            "default": space?.folder == tree.defaultFolder,
        ]
        object["color"] = space?.color.rawValue
        object["icon"] = space?.icon
        object["position"] = space.flatMap { SpaceOrderPolicy.position(of: $0.folder, in: tree.spaces.spaces) }
        return object
    }

    static func line(_ object: [String: Any]) -> String {
        var parts = [object["path"] as? String ?? ""]
        if let position = object["position"] as? Int { parts.append("place \(position)") }
        if let color = object["color"] as? String { parts.append(color) }
        if let icon = object["icon"] as? String { parts.append(icon) }
        let notes = object["notes"] as? Int ?? 0
        parts.append(notes == 1 ? "1 note" : "\(notes) notes")
        if object["project"] as? Bool == true { parts.append("project") }
        if object["default"] as? Bool == true { parts.append("default folder") }
        return parts.joined(separator: "\t")
    }
}
