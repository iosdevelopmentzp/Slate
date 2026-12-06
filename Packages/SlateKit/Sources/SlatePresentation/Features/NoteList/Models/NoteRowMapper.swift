import Foundation
import SlateDomain
import SlateUI

enum NoteRowMapper {

    static func model(for summary: NoteSummary, sort: NoteSort = .updated, now: Date, calendar: Calendar = .current, changedByAgent: Bool = false) -> NoteRowModel {
        NoteRowModel(
            id: summary.id,
            path: summary.path,
            title: summary.title.isEmpty ? StemPolicy.untitled : summary.title,
            preview: summary.preview.trimmingCharacters(in: .whitespacesAndNewlines),
            date: ListDate.text(NoteListGroupMapper.date(of: summary, sort: sort), now: now, calendar: calendar),
            isPinned: summary.pinned,
            changedByAgent: changedByAgent
        )
    }

    static func moveTargets(spaces: [Space], tree: FolderTree) -> [MoveTargetModel] {
        let icons = Dictionary(spaces.map { ($0.folder, FolderRowMapper.icon(for: $0)) }, uniquingKeysWith: { first, _ in first })
        return tree.moveTargets(spaces: spaces.map(\.folder)).map { node in
            MoveTargetModel(
                id: node.id,
                title: node.id.components.joined(separator: " › "),
                icon: node.id.isSpace ? (icons[node.id.space] ?? "folder.fill") : "folder"
            )
        }
    }

    static func moveTargets(for summary: NoteSummary, among targets: [MoveTargetModel]) -> [MoveTargetModel] {
        moveTargets(in: summary.path, among: targets)
    }

    static func moveTargets(in path: VaultPath, among targets: [MoveTargetModel]) -> [MoveTargetModel] {
        let folder = path.folder
        return targets.filter { $0.id.rawValue != folder }
    }

    static func moveTargets(for summary: NoteSummary, spaces: [Space], folders: [FolderPath]) -> [MoveTargetModel] {
        moveTargets(for: summary, among: moveTargets(spaces: spaces, tree: FolderTree(folders)))
    }
}
