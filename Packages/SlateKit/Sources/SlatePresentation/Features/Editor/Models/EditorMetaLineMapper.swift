import Foundation
import SlateDomain
import SlateUI

enum EditorMetaLineMapper {
    static func items(task: TaskLineModel?, linkCount: Int, modified: Date, headerLines: Int, now: Date, calendar: Calendar = .current) -> [EditorMetaItem] {
        var items: [EditorMetaItem] = []
        if let task {
            items.append(.status(task.status, task.statusTag))
            if let ticket = task.ticket { items.append(.ticket(ticket)) }
            if let branch = task.branch { items.append(.branch(branch)) }
        }
        if linkCount > 0 {
            items.append(.links(CountText.count(linkCount, "link here", "links here")))
        }
        items.append(.edited("Edited \(ListDate.text(modified, now: now, calendar: calendar))"))
        if headerLines > 0 {
            items.append(.headerLines(CountText.count(headerLines, "extra header line")))
        }
        return items
    }
}
