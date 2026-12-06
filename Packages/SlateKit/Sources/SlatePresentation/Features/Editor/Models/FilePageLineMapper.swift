import Foundation
import SlateDomain
import SlateUI

enum FilePageLineMapper {
    static func detail(for meta: FileMeta, now: Date, calendar: Calendar = .current) -> String {
        "\(ByteFormat.text(Int64(meta.size))) · Edited \(ListDate.text(meta.modified, now: now, calendar: calendar))"
    }

    static func isPreviewOnly(_ content: FileViewerStore.Content) -> Bool {
        content == .preview
    }
}
