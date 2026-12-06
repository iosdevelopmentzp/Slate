import Foundation
import SlateDomain
import Testing
@testable import SlatePresentation

@MainActor
@Suite struct NoteListGroupMapperTests {
    private let calendar: Calendar = {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "UTC") ?? .gmt
        return calendar
    }()

    private func date(_ month: Int, _ day: Int, _ hour: Int = 12) -> Date {
        calendar.date(from: DateComponents(year: 2026, month: month, day: day, hour: hour)) ?? .distantPast
    }

    private var now: Date {
        date(12, 6, 15)
    }

    private func note(_ id: String, updated: Date, created: Date? = nil, pinned: Bool = false) -> NoteSummary {
        NoteSummary(id: NoteID(rawValue: id), path: VaultPath(rawValue: "Notes/\(id).md"), title: id, pinned: pinned, created: created, updated: updated, preview: "")
    }

    @Test func theDateSortMakesPinnedThenDayGroups() {
        let notes = [
            note("p", updated: date(1, 1), pinned: true),
            note("t", updated: date(12, 6, 1)),
            note("y", updated: date(12, 5, 23)),
            note("w", updated: date(11, 30, 0)),
            note("e", updated: date(11, 29, 23)),
        ]

        let sections = NoteListGroupMapper.sections(for: notes, sort: .updated, now: now, calendar: calendar)

        #expect(sections.map(\.id) == [.pinned, .today, .yesterday, .thisWeek, .earlier])
        #expect(sections.map { $0.notes.map(\.id.rawValue) } == [["p"], ["t"], ["y"], ["w"], ["e"]])
        #expect(sections.map(\.title) == ["Pinned", "Today", "Yesterday", "This week", "Earlier"])
    }

    @Test func emptyGroupsAreLeftOut() {
        let notes = [note("a", updated: date(12, 6)), note("b", updated: date(12, 6, 2)), note("c", updated: date(3, 1))]

        let sections = NoteListGroupMapper.sections(for: notes, sort: .updated, now: now, calendar: calendar)

        #expect(sections.map(\.id) == [.today, .earlier])
        #expect(sections.first?.notes.count == 2)
    }

    @Test func theCreatedSortGroupsByTheDateOfCreation() {
        let notes = [note("a", updated: date(12, 6), created: date(10, 1))]

        let sections = NoteListGroupMapper.sections(for: notes, sort: .created, now: now, calendar: calendar)

        #expect(sections.map(\.id) == [.earlier])
    }

    @Test func theTitleSortMakesPinnedThenNotes() {
        let notes = [note("p", updated: date(12, 6), pinned: true), note("a", updated: date(12, 6)), note("b", updated: date(1, 1))]

        let sections = NoteListGroupMapper.sections(for: notes, sort: .title, now: now, calendar: calendar)

        #expect(sections.map(\.id) == [.pinned, .notes])
        #expect(sections.last?.notes.map(\.id.rawValue) == ["a", "b"])
    }

    @Test func aListOfOnlyNotesHasNoHeader() {
        let notes = [NoteListSection(id: .notes, notes: [])]

        #expect(NoteListGroupMapper.showsHeaders(notes, hasFolders: false, hasFiles: false) == false)
        #expect(NoteListGroupMapper.showsHeaders(notes, hasFolders: true, hasFiles: false))
        #expect(NoteListGroupMapper.showsHeaders(notes, hasFolders: false, hasFiles: true))
        #expect(NoteListGroupMapper.showsHeaders([NoteListSection(id: .today, notes: [])], hasFolders: false, hasFiles: false))
    }
}
