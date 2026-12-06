import Foundation
import SlateDomain
import SlateUI

enum FileRowMapper {
    static func model(for meta: FileMeta, now: Date, calendar: Calendar = .current) -> FileRowModel {
        FileRowModel(
            id: meta.path,
            name: meta.path.fileName,
            detail: "\(ByteFormat.text(Int64(meta.size))) · \(ListDate.text(meta.modified, now: now, calendar: calendar))",
            isImage: AttachmentPolicy.isImage(meta.path.fileName)
        )
    }
}
