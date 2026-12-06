import Foundation
import SlateUI

struct ActivityRowModel: Identifiable, Equatable {
    let id: UUID
    let title: String
    let detail: String
    let date: String
    let systemImage: String
    let tint: Tint

    var copyText: String {
        detail.isEmpty ? title : "\(title)\n\(detail)"
    }

    static let preview = ActivityRowModel(
        id: UUID(),
        title: "Cannot save a version",
        detail: "git: index.lock exists",
        date: "2 min. ago",
        systemImage: "exclamationmark.triangle.fill",
        tint: .orange
    )
}
