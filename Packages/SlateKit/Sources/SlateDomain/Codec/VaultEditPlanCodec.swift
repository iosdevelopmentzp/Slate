import Foundation

package enum VaultEditPlanCodec {
    package static let version = 1

    static let keys: [String: [String]] = [
        "folder.new": ["path"],
        "folder.rename": ["folder", "name"],
        "folder.move": ["folder", "into", "top"],
        "folder.delete": ["folder"],
        "folder.look": ["folder", "color", "icon"],
        "folder.order": ["folder", "before", "after", "first", "last"],
        "note.move": ["note", "to"],
        "note.rename": ["note", "title"],
        "note.trash": ["note"],
        "note.restore": ["note"],
        "note.pin": ["note", "pinned"],
        "file.move": ["file", "to"],
        "file.rename": ["file", "name"],
        "file.trash": ["file"],
    ]

    package static let kinds = [
        "folder.new", "folder.rename", "folder.move", "folder.delete", "folder.look", "folder.order",
        "note.move", "note.rename", "note.trash", "note.restore", "note.pin",
        "file.move", "file.rename", "file.trash",
    ]

    package static func decode(_ data: Data) throws -> VaultEditPlan {
        guard let root = try? JSONSerialization.jsonObject(with: data) else { throw PlanError.notJSON }
        let list: Any?
        if let object = root as? [String: Any] {
            if let version = object["version"] {
                guard let number = version as? Int, number == Self.version else { throw PlanError.version((version as? Int) ?? 0) }
            }
            list = object["steps"]
        } else {
            list = root
        }
        guard let steps = list as? [Any], steps.isEmpty == false else { throw PlanError.noSteps }
        return VaultEditPlan(steps: try steps.enumerated().map { try edit($0.element, number: $0.offset + 1) })
    }

    package static func encode(_ plan: VaultEditPlan) -> Data {
        let object: [String: Any] = ["version": version, "steps": plan.steps.map(object)]
        return (try? JSONSerialization.data(withJSONObject: object, options: [.prettyPrinted, .sortedKeys, .withoutEscapingSlashes])) ?? Data()
    }

    package static func edit(_ value: Any, number: Int, anyIcon: Bool = false) throws -> VaultEdit {
        guard let object = value as? [String: Any], let kind = object["do"] as? String else { throw PlanError.notAnObject(number) }
        guard let accepted = keys[kind] else { throw PlanError.unknownStep(number, kind) }
        if let unknown = object.keys.filter({ $0 != "do" && accepted.contains($0) == false }).sorted().first {
            throw PlanError.unknownKey(number, kind, unknown, accepted: accepted)
        }
        let step = Step(object: object, number: number, kind: kind)
        switch kind {
        case "folder.new":
            return .folderNew(FolderPath(rawValue: try step.text("path")))
        case "folder.rename":
            return .folderRename(try step.folder(), name: try step.text("name"))
        case "folder.move":
            return .folderMove(try step.folder(), into: try step.into())
        case "folder.delete":
            return .folderDelete(try step.folder())
        case "folder.look":
            return .folderLook(try step.folder(), color: try step.color(), icon: try step.icon(any: anyIcon))
        case "folder.order":
            return .folderOrder(try step.folder(), place: try step.place())
        case "note.move":
            return .noteMove(try step.path("note"), to: FolderPath(rawValue: try step.text("to")))
        case "note.rename":
            return .noteRename(try step.path("note"), title: try step.text("title"))
        case "note.trash":
            return .noteTrash(try step.path("note"))
        case "note.restore":
            return .noteRestore(try step.path("note"))
        case "note.pin":
            return .notePin(try step.path("note"), pinned: try step.flag("pinned") ?? true)
        case "file.move":
            return .fileMove(try step.path("file"), to: FolderPath(rawValue: try step.text("to")))
        case "file.rename":
            return .fileRename(try step.path("file"), name: try step.text("name"))
        default:
            return .fileTrash(try step.path("file"))
        }
    }

    package static func object(_ edit: VaultEdit) -> [String: Any] {
        var object: [String: Any] = ["do": edit.kind]
        switch edit {
        case .folderNew(let folder):
            object["path"] = folder.rawValue
        case .folderRename(let folder, let name):
            object["folder"] = folder.rawValue
            object["name"] = name
        case .folderMove(let folder, let parent):
            object["folder"] = folder.rawValue
            if let parent { object["into"] = parent.rawValue } else { object["top"] = true }
        case .folderDelete(let folder):
            object["folder"] = folder.rawValue
        case .folderLook(let folder, let color, let icon):
            object["folder"] = folder.rawValue
            object["color"] = color?.rawValue
            object["icon"] = icon
        case .folderOrder(let folder, let place):
            object["folder"] = folder.rawValue
            switch place {
            case .before(let other): object["before"] = other.rawValue
            case .after(let other): object["after"] = other.rawValue
            case .first: object["first"] = true
            case .last: object["last"] = true
            }
        case .noteMove(let path, let folder), .fileMove(let path, let folder):
            object[edit.kind.hasPrefix("note") ? "note" : "file"] = path.rawValue
            object["to"] = folder.rawValue
        case .noteRename(let path, let title):
            object["note"] = path.rawValue
            object["title"] = title
        case .noteTrash(let path), .noteRestore(let path):
            object["note"] = path.rawValue
        case .notePin(let path, let pinned):
            object["note"] = path.rawValue
            object["pinned"] = pinned
        case .fileRename(let path, let name):
            object["file"] = path.rawValue
            object["name"] = name
        case .fileTrash(let path):
            object["file"] = path.rawValue
        }
        return object
    }
}
