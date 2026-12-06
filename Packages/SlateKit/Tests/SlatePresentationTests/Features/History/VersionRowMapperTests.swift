import Foundation
import SlateDomain
import SlateUI
import Testing
@testable import SlatePresentation

@MainActor
@Suite struct VersionRowMapperTests {
    private let now = Date(timeIntervalSince1970: 1_800_000_000)

    @Test func aNamedVersionShowsItsName() {
        let model = VersionRowMapper.model(for: Snapshot(hash: "a", date: now, message: "version: before refactor"), now: now)

        #expect(model.title == "before refactor")
        #expect(model.isNamed)
        #expect(model.badge == nil)
    }

    @Test func anAgentVersionHasTheAgentBadge() {
        let model = VersionRowMapper.model(for: Snapshot(hash: "a", date: now, message: "agent: log_progress ABC-1 Fix"), now: now)

        #expect(model.isNamed == false)
        #expect(model.badge == VersionRowMapper.agentBadge)
        #expect(model.title.isEmpty == false)
    }

    @Test func theAgentBadgeUsesTheAgentIconNotTheAskClaudeIcon() {
        #expect(VersionRowMapper.agentBadge.systemImage == "wand.and.stars")
        #expect(VersionRowMapper.agentBadge.tint == .purple)
    }

    @Test func rowsKeepTheOrderOfTheVersions() {
        let snapshots = [
            Snapshot(hash: "b", date: now, message: "version: second"),
            Snapshot(hash: "a", date: now.addingTimeInterval(-60), message: "auto"),
        ]

        let models = VersionRowMapper.models(for: snapshots, now: now)

        #expect(models.map(\.id) == ["b", "a"])
        #expect(models.first?.title == "second")
    }

    @Test func aChangeListsItsFilesInsideTheFolder() {
        let folder = FolderPath(rawValue: "Work")
        let change = SnapshotChange(
            snapshot: Snapshot(hash: "a", date: now, message: "agent: add_file crash.log"),
            files: [
                ChangedFile(path: VaultPath(rawValue: "Work/Meetings/Week 49.md"), kind: .changed),
                ChangedFile(path: VaultPath(rawValue: "Work/crash.log"), kind: .added),
                ChangedFile(path: VaultPath(rawValue: "Work/Old.md"), kind: .removed),
            ]
        )

        let model = VersionRowMapper.change(change, in: folder, now: now)

        #expect(model.id == "a")
        #expect(model.summary == "Added crash.log")
        #expect(model.badge == VersionRowMapper.agentBadge)
        #expect(model.files.map(\.name) == ["Meetings/Week 49.md", "crash.log", "Old.md"])
        #expect(model.files.map(\.systemImage) == ["pencil.circle", "plus.circle", "minus.circle"])
        #expect(model.files.map(\.isRemoved) == [false, false, true])
        #expect(model.more == nil)
    }

    @Test func aLongChangeShowsSixFilesAndCountsTheRest() {
        let folder = FolderPath(rawValue: "Work")
        let files = (1...9).map { ChangedFile(path: VaultPath(rawValue: "Work/\($0).md"), kind: .changed) }
        let change = SnapshotChange(snapshot: Snapshot(hash: "a", date: now, message: "auto"), files: files)

        let model = VersionRowMapper.change(change, in: folder, now: now)

        #expect(model.files.count == VersionRowMapper.shownFiles)
        #expect(model.more == "and 3 more")
        #expect(model.isNamed == false)
        #expect(model.badge == nil)
    }

    @Test func aFileOutsideTheFolderKeepsItsWholePath() {
        let file = VersionRowMapper.file(ChangedFile(path: VaultPath(rawValue: "Other/A.md"), kind: .added), in: FolderPath(rawValue: "Work"))

        #expect(file.name == "Other/A.md")
    }

    @Test func aChangeSaysWhatHappenedInPlainWords() {
        func summary(_ message: String) -> String {
            VersionRowMapper.summary(of: SnapshotChange(snapshot: Snapshot(hash: "a", date: now, message: message), files: []))
        }

        #expect(summary("agent: log_progress ABC-1 Fix") == "Logged progress in ABC-1 Fix")
        #expect(summary("agent: add_file crash.log") == "Added crash.log")
        #expect(summary("version: done") == "done")
        #expect(summary("snapshot: 3 files") == "Saved by Slate")
        #expect(summary("history of MyApp cleared") == "History cleared")
    }

    @Test func theVersionBeforeAChangeIsTheNewestNotLaterThanIt() {
        let old = Snapshot(hash: "a", date: Date(timeIntervalSince1970: 100), message: "auto")
        let before = Snapshot(hash: "b", date: Date(timeIntervalSince1970: 200), message: "agent: update_section")
        let after = Snapshot(hash: "c", date: Date(timeIntervalSince1970: 300), message: "auto")

        #expect(VersionRowMapper.version(before: Date(timeIntervalSince1970: 250), in: [after, before, old]) == before)
        #expect(VersionRowMapper.version(before: Date(timeIntervalSince1970: 50), in: [after, before, old]) == nil)
    }
}
