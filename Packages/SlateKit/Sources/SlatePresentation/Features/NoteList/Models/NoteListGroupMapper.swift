import Foundation
import SlateDomain
import SlateUI

enum NoteListGroupMapper {

    static func sections(for notes: [NoteSummary], sort: NoteSort, now: Date, calendar: Calendar) -> [NoteListSection] {
        var sections: [NoteListSection] = []
        for summary in notes {
            let group = group(of: summary, sort: sort, now: now, calendar: calendar)
            if sections.last?.id == group {
                sections[sections.count - 1].notes.append(summary)
            } else {
                sections.append(NoteListSection(id: group, notes: [summary]))
            }
        }
        return sections
    }

    static func group(of summary: NoteSummary, sort: NoteSort, now: Date, calendar: Calendar) -> NoteListGroup {
        if summary.pinned { return .pinned }
        guard sort != .title else { return .notes }
        let days = ListDateForm.daysBefore(now, of: date(of: summary, sort: sort), calendar: calendar)
        switch days {
        case ...0: return .today
        case 1: return .yesterday
        case ..<ListDateForm.weekDays: return .thisWeek
        default: return .earlier
        }
    }

    static func date(of summary: NoteSummary, sort: NoteSort) -> Date {
        sort == .created ? summary.created : summary.updated
    }

    static func showsHeaders(_ sections: [NoteListSection], hasFolders: Bool, hasFiles: Bool) -> Bool {
        guard sections.count == 1, sections.first?.id == .notes else { return true }
        return hasFolders || hasFiles
    }
}
