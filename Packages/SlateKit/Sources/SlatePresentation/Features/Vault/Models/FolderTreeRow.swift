import Foundation
import SlateDomain
import SlateUI

struct FolderTreeRow: Identifiable, Equatable {
    let id: FolderPath
    let title: String
    let icon: String
    let tint: Tint
    let level: Int
    let disclosure: FolderDisclosure
    let isProject: Bool
    let repository: String?
    let canDelete: Bool
    let deleteTarget: String

    var space: SpaceName {
        id.space
    }

    var isSpace: Bool {
        id.isSpace
    }

    static let preview = FolderTreeRow(
        id: FolderPath(rawValue: "Ideas"),
        title: "Ideas",
        icon: "lightbulb.fill",
        tint: .yellow,
        level: 0,
        disclosure: .empty,
        isProject: false,
        repository: nil,
        canDelete: true,
        deleteTarget: "Notes"
    )
}
