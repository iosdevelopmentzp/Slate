import Foundation
import SlateDomain
import SlateUI

enum ListToolbarMapper {
    static func model(source: ListSource, noteCount: Int) -> ListToolbarModel {
        ListToolbarModel(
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
}
