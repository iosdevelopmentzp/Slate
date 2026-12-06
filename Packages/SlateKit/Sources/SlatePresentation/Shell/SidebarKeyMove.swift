import Foundation
import SlateDomain

enum SidebarKeyMove {
    static func items(folderRows: [FolderTreeRow], projectRows: [FolderTreeRow]) -> [SidebarKeyItem] {
        let folders = (folderRows + projectRows).map { row in
            SidebarKeyItem(source: .showing(row.id), folder: row.id, disclosure: row.disclosure)
        }
        return [SidebarKeyItem(source: .all, folder: nil, disclosure: .none)] + folders + [SidebarKeyItem(source: .trash, folder: nil, disclosure: .none)]
    }

    static func target(from current: ListSource, in items: [SidebarKeyItem], by offset: Int) -> ListSource? {
        guard items.isEmpty == false, offset != 0 else { return nil }
        guard let position = items.firstIndex(where: { $0.source == current }) else {
            return offset > 0 ? items.first?.source : items.last?.source
        }
        let next = min(max(position + offset, 0), items.count - 1)
        return next == position ? nil : items[next].source
    }

    static func right(from current: ListSource, in items: [SidebarKeyItem]) -> SidebarKeyAction? {
        guard let item = items.first(where: { $0.source == current }), let folder = item.folder, item.disclosure == .collapsed else { return nil }
        return .expand(folder)
    }

    static func left(from current: ListSource, in items: [SidebarKeyItem]) -> SidebarKeyAction? {
        guard let item = items.first(where: { $0.source == current }), let folder = item.folder else { return nil }
        if item.disclosure == .expanded {
            return .collapse(folder)
        }
        guard let parent = folder.parent else { return nil }
        return .show(.showing(parent))
    }
}
