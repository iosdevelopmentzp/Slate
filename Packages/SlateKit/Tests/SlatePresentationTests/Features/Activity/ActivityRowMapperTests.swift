import Foundation
import SlateDomain
import SlateUI
import Testing
@testable import SlatePresentation

@MainActor
@Suite struct ActivityRowMapperTests {
    private let now = Date(timeIntervalSince1970: 1_800_000_000)

    @Test func eachOutcomeHasItsIconAndTint() {
        #expect(ActivityRowMapper.icon(for: .success) == "checkmark.circle.fill")
        #expect(ActivityRowMapper.icon(for: .failure) == "exclamationmark.triangle.fill")
        #expect(ActivityRowMapper.icon(for: .info) == "info.circle.fill")
        #expect(ActivityRowMapper.tint(for: .success) == .green)
        #expect(ActivityRowMapper.tint(for: .failure) == .orange)
        #expect(ActivityRowMapper.tint(for: .info) == .blue)
    }

    @Test func aRowKeepsTheEventAndDatesIt() {
        let id = UUID()
        let event = ActivityEvent(id: id, title: "Cannot save a version", detail: "index.lock", date: now.addingTimeInterval(-120), outcome: .failure)

        let model = ActivityRowMapper.model(for: event, now: now)

        #expect(model.id == id)
        #expect(model.title == "Cannot save a version")
        #expect(model.detail == "index.lock")
        #expect(model.date == event.date.relativeDescription(to: now))
        #expect(model.systemImage == "exclamationmark.triangle.fill")
        #expect(model.tint == .orange)
    }

    @Test func rowsKeepTheOrderOfTheLog() {
        let events = [
            ActivityEvent(id: UUID(), title: "new", detail: "", date: now, outcome: .info),
            ActivityEvent(id: UUID(), title: "old", detail: "", date: now.addingTimeInterval(-60), outcome: .success),
        ]

        #expect(ActivityRowMapper.models(for: events, now: now).map(\.title) == ["new", "old"])
    }

    @Test func theCopiedTextLeavesOutAnEmptyDetail() {
        let bare = ActivityRowMapper.model(for: ActivityEvent(id: UUID(), title: "Backed up", detail: "", date: now, outcome: .success), now: now)
        let full = ActivityRowMapper.model(for: ActivityEvent(id: UUID(), title: "Push failed", detail: "no network", date: now, outcome: .failure), now: now)

        #expect(bare.copyText == "Backed up")
        #expect(full.copyText == "Push failed\nno network")
    }
}
