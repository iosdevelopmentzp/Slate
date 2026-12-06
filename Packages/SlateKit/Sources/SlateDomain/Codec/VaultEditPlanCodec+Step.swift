import Foundation

extension VaultEditPlanCodec {
    struct Step {
        let object: [String: Any]
        let number: Int
        let kind: String

        func text(_ key: String) throws -> String {
            guard let value = object[key] else { throw PlanError.missingKey(number, kind, key) }
            guard let text = value as? String, text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty == false else {
                throw PlanError.badValue(number, kind, "\(key) must be text that is not empty.")
            }
            return text.trimmingCharacters(in: .whitespacesAndNewlines)
        }

        func optionalText(_ key: String) throws -> String? {
            guard object[key] != nil else { return nil }
            return try text(key)
        }

        func flag(_ key: String) throws -> Bool? {
            guard let value = object[key] else { return nil }
            guard let flag = value as? Bool else { throw PlanError.badValue(number, kind, "\(key) must be true or false.") }
            return flag
        }

        func folder() throws -> FolderPath {
            FolderPath(rawValue: try text("folder"))
        }

        func path(_ key: String) throws -> VaultPath {
            VaultPath(rawValue: try text(key))
        }

        func into() throws -> FolderPath? {
            let into = try optionalText("into")
            let top = try flag("top") ?? false
            guard (into != nil) != top else { throw PlanError.badValue(number, kind, "Give into with a folder, or top: true.") }
            return into.map(FolderPath.init(rawValue:))
        }

        func color() throws -> SpaceColor? {
            guard let text = try optionalText("color") else { return nil }
            guard let color = SpaceColor(rawValue: text.lowercased()) else {
                throw PlanError.badValue(number, kind, VaultEditError.unknownColor(text).localizedDescription)
            }
            return color
        }

        func icon(any: Bool) throws -> String? {
            guard let text = try optionalText("icon") else { return nil }
            if any { return text }
            guard let icon = SpaceIcon.named(text) else {
                throw PlanError.badValue(number, kind, VaultEditError.unknownIcon(text).localizedDescription)
            }
            return icon.symbol
        }

        func place() throws -> SpacePlace {
            let before = try optionalText("before")
            let after = try optionalText("after")
            let first = try flag("first") ?? false
            let last = try flag("last") ?? false
            guard [before != nil, after != nil, first, last].filter({ $0 }).count == 1 else {
                throw PlanError.badValue(number, kind, "Give one of before, after, first: true or last: true.")
            }
            if let before { return .before(SpaceName(rawValue: before)) }
            if let after { return .after(SpaceName(rawValue: after)) }
            return first ? .first : .last
        }
    }
}
