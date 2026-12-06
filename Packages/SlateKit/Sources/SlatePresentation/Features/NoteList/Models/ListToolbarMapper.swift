import Foundation
import SlateDomain
import SlateUI

enum ListToolbarMapper {
    static func model(source: ListSource, noteCount: Int) -> ListToolbarModel {
        ListToolbarModel(
            path: path(for: source),
            title: title(for: source),
            count: CountText.count(noteCount, "note"),
            canSort: source != .trash,
            changesFolder: source.folder,
            canCreate: source != .trash
        )
    }

    static func title(for source: ListSource) -> String {
        switch source {
        case .all: "All notes"
        case .trash: "Trash"
        case .space(let name): name.rawValue
        case .folder(let folder): folder.name
        }
    }

    static func path(for source: ListSource) -> [ListToolbarPathPart] {
        guard case .folder(let folder) = source else { return [] }
        var parts: [ListToolbarPathPart] = []
        var current = folder.parent
        while let parent = current {
            parts.insert(ListToolbarPathPart(id: parent, name: parent.name), at: 0)
            current = parent.parent
        }
        return parts
    }
}
