import Foundation
import SlateUI

struct VersionChangeModel: Identifiable, Equatable {
    let id: String
    let summary: String
    let isNamed: Bool
    let badge: TagModel?
    let date: String
    let files: [VersionChangeFile]
    let more: String?
}
