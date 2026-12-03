import Foundation
import SlateDomain
import SlateUI

struct NoteLocationModel: Equatable {
    let icon: String
    let tint: Tint
    let segments: [LocationSegment]
    let variants: [[LocationItem]]

    static let preview = NoteLocationMapper.model(
        for: VaultPath(rawValue: "Work/iOS/ABC-123 Login/ABC-123 Login.md"),
        spaces: [Space(folder: SpaceName(rawValue: "Work"), color: .orange)]
    )
}
