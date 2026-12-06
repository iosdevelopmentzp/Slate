import Foundation
import SlateDomain
import SlateUI

enum FolderRowMapper {

    static func model(for space: Space, count: Int, defaultFolder: SpaceName) -> FolderRowModel {
        var model = FolderRowModel(
            id: FolderPath(space: space.folder),
            title: space.folder.rawValue,
            icon: icon(for: space),
            tint: FolderTint.tint(space.color),
            color: space.color,
            count: count,
            canDelete: space.folder != defaultFolder,
            deleteQuestion: question(for: space.folder.rawValue, count: count, target: defaultFolder.rawValue)
        )
        model.isProject = space.isProject
        model.repository = space.project?.repositories.first
        return model
    }

    static func model(forSubfolder folder: FolderPath, space: Space?, count: Int) -> FolderRowModel {
        let color = space?.color ?? .blue
        return FolderRowModel(
            id: folder,
            title: folder.name,
            icon: "folder",
            tint: FolderTint.tint(color),
            color: color,
            count: count,
            canDelete: true,
            deleteQuestion: question(for: folder.name, count: count, target: folder.parent?.name ?? folder.space.rawValue)
        )
    }

    static func model(forTask folder: FolderPath, space: Space?, count: Int, note: NoteSummary?) -> FolderRowModel {
        var model = model(forSubfolder: folder, space: space, count: count)
        guard let note else { return model }
        let status = note.status ?? .todo
        model.status = TaskStatusMapper.tag(for: status)
        model.ticket = note.ticket
        model.statusRank = TaskStatusMapper.rank(status)
        return model
    }

    static func row(for space: Space, defaultFolder: SpaceName, disclosure: FolderDisclosure) -> FolderTreeRow {
        FolderTreeRow(
            id: FolderPath(space: space.folder),
            title: space.folder.rawValue,
            icon: icon(for: space),
            tint: FolderTint.tint(space.color),
            level: 0,
            disclosure: disclosure,
            isProject: space.isProject,
            repository: space.project?.repositories.first,
            canDelete: space.folder != defaultFolder,
            deleteTarget: defaultFolder.rawValue
        )
    }

    static func row(for node: FolderNode, space: Space?) -> FolderTreeRow {
        FolderTreeRow(
            id: node.id,
            title: node.id.name,
            icon: "folder",
            tint: FolderTint.tint(space?.color ?? .blue),
            level: node.level,
            disclosure: disclosure(hasChildren: node.hasChildren, isExpanded: node.isExpanded),
            isProject: false,
            repository: nil,
            canDelete: true,
            deleteTarget: node.id.parent?.name ?? node.id.space.rawValue
        )
    }

    static func disclosure(hasChildren: Bool, isExpanded: Bool) -> FolderDisclosure {
        guard hasChildren else { return .empty }
        return isExpanded ? .expanded : .collapsed
    }

    static func look(isSelected: Bool, isDropTarget: Bool, isDotFolder: Bool) -> FolderRowLook {
        FolderRowLook(
            isSelected: isSelected && isDropTarget == false,
            isDropTarget: isDropTarget,
            showsDot: isDotFolder && isSelected == false && isDropTarget == false
        )
    }

    static func deleteQuestion(for row: FolderTreeRow, count: Int) -> String {
        question(for: row.title, count: count, target: row.deleteTarget)
    }

    static func shortDeleteQuestion(for row: FolderTreeRow) -> String {
        "Delete \u{201C}\(row.title)\u{201D}?"
    }

    static func icon(for space: Space) -> String {
        guard let icon = space.icon, icon.isEmpty == false, icon != "folder" else { return "folder.fill" }
        return icon
    }

    private static func question(for folder: String, count: Int, target: String) -> String {
        let name = "\u{201C}\(folder)\u{201D}"
        switch count {
        case 0: return "Delete \(name)? It has no notes."
        case 1: return "Delete \(name)? Its note moves to \(target)."
        default: return "Delete \(name)? Its \(count) notes move to \(target)."
        }
    }
}
