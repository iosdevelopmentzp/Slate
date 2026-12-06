import Foundation
import SlateDomain

struct EditorPageModel: Equatable {
    let id: NoteID
    let path: VaultPath
    let isHeaderOpaque: Bool
    let metaItems: [EditorMetaItem]
    let headerLines: [String]
    let collapsedSections: [String]

    static let preview = EditorPageModel(
        id: NoteID(rawValue: "preview"),
        path: VaultPath(rawValue: "MyApp/ABC-123 Fix login/ABC-123 Fix login.md"),
        isHeaderOpaque: false,
        metaItems: [
            .status(TaskLineModel.preview.status, TaskLineModel.preview.statusTag),
            .ticket("ABC-123"),
            .branch("feature/ABC-123-fix-login"),
            .links("3 links here"),
            .edited("Edited 14:24"),
            .headerLines("2 extra header lines"),
        ],
        headerLines: ["aliases:", "  - Login"],
        collapsedSections: []
    )
}
