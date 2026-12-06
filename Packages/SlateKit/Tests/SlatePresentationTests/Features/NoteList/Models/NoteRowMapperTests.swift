import Foundation
import SlateDomain
import SlateUI
import Testing
@testable import SlatePresentation

@Suite struct NoteRowMapperTests {
    private let now = Date(timeIntervalSince1970: 1_800_000_000)

    private func summary(title: String = "Idea", pinned: Bool = false) -> NoteSummary {
        NoteSummary(id: NoteID(rawValue: "a"), path: VaultPath(rawValue: "Notes/Idea.md"), title: title, type: "note", pinned: pinned, updated: now.addingTimeInterval(-60), preview: "p")
    }

    @Test func noteShowsTitlePreviewAndDate() {
        let model = NoteRowMapper.model(for: summary(), now: now)

        #expect(model.title == "Idea")
        #expect(model.preview == "p")
        #expect(model.date.isEmpty == false)
        #expect(model.isPinned == false)
    }

    @Test func theDateFollowsTheListDateForm() {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "UTC") ?? .gmt
        let summary = summary()

        let model = NoteRowMapper.model(for: summary, now: now, calendar: calendar)

        #expect(model.date == ListDate.text(summary.updated, now: now, calendar: calendar))
        #expect(model.path == summary.path)
    }

    @Test func theCreatedSortShowsTheDateOfCreation() {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "UTC") ?? .gmt
        let created = now.addingTimeInterval(-90 * 86_400)
        let summary = NoteSummary(id: NoteID(rawValue: "a"), path: VaultPath(rawValue: "Notes/A.md"), title: "A", created: created, updated: now, preview: "")

        let model = NoteRowMapper.model(for: summary, sort: .created, now: now, calendar: calendar)

        #expect(model.date == ListDate.text(created, now: now, calendar: calendar))
    }

    @Test func aPreviewOfOnlySpaceIsEmpty() {
        let summary = NoteSummary(id: NoteID(rawValue: "a"), path: VaultPath(rawValue: "Notes/A.md"), title: "A", updated: now, preview: "  \n ")

        #expect(NoteRowMapper.model(for: summary, now: now).preview.isEmpty)
    }

    @Test func emptyTitleReadsUntitledAndPinIsCarried() {
        let model = NoteRowMapper.model(for: summary(title: "", pinned: true), now: now)

        #expect(model.title == "Untitled")
        #expect(model.isPinned)
    }

    @Test func moveTargetsListEveryFolderButTheCurrentOne() {
        let spaces = [Space(folder: SpaceName(rawValue: "Notes")), Space(folder: SpaceName(rawValue: "Work"), icon: "briefcase.fill")]
        let folders = [FolderPath(rawValue: "Work/Clients"), FolderPath(rawValue: "Work/Clients/2026")]

        let targets = NoteRowMapper.moveTargets(for: summary(), spaces: spaces, folders: folders)

        #expect(targets.map(\.title) == ["Work", "Work › Clients", "Work › Clients › 2026"])
        #expect(targets.map(\.icon) == ["briefcase.fill", "folder", "folder"])
    }
}
