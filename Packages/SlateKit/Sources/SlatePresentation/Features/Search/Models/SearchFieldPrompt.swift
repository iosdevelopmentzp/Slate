import Foundation
import SlateDomain

enum SearchFieldPrompt {
    static func text(for source: ListSource) -> String {
        switch source {
        case .all: "Search all notes"
        case .trash: "Filter the Trash by title"
        case .space(let name): "Search in \(name.rawValue)"
        case .folder(let folder): "Search in \(folder.name)"
        }
    }
}
