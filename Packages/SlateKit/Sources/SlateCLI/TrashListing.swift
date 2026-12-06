import Foundation
import SlateDomain

enum TrashListing {
    static func objects(_ items: [TrashItem]) -> [[String: Any]] {
        let formatter = ISO8601DateFormatter()
        return items.filter(\.originalPath.isNote).sorted { $0.trashedAt > $1.trashedAt }.map { item in
            ["path": item.originalPath.rawValue, "title": item.originalPath.stem, "trashed": formatter.string(from: item.trashedAt)]
        }
    }

    static func line(_ object: [String: Any]) -> String {
        [object["path"] as? String ?? "", object["trashed"] as? String ?? ""].joined(separator: "\t")
    }
}
