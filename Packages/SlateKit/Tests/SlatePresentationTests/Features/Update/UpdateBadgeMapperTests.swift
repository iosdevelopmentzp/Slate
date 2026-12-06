import Foundation
import SlateDomain
import Testing
@testable import SlatePresentation

@MainActor
@Suite struct UpdateBadgeMapperTests {
    @Test func titlesFollowTheState() {
        let start = Date(timeIntervalSince1970: 0)
        let one = [UpdateCommit(hash: "a", subject: "x")]

        #expect(UpdateBadgeMapper.title(for: .idle, now: start) == nil)
        #expect(UpdateBadgeMapper.title(for: .available(one), now: start) == "Update available · 1 change")
        #expect(UpdateBadgeMapper.title(for: .running(.building, startedAt: start), now: Date(timeIntervalSince1970: 83)) == "Building · 1:23")
        #expect(UpdateBadgeMapper.title(for: .failed("x"), now: start) == "Update failed")
    }

    @Test func theDetailsTitleFollowsTheState() {
        #expect(UpdateBadgeMapper.detailsTitle(for: .available([UpdateCommit(hash: "a", subject: "x")])) == "New in Slate")
        #expect(UpdateBadgeMapper.detailsTitle(for: .failed("x")) == "Update failed")
        #expect(UpdateBadgeMapper.detailsTitle(for: .idle) == nil)
        #expect(UpdateBadgeMapper.detailsTitle(for: .running(.building, startedAt: Date(timeIntervalSince1970: 0))) == nil)
    }

    @Test func theLogShowsItsTailOrSaysThereIsNone() {
        let log = (1...50).map { "line \($0)" }.joined(separator: "\n")

        #expect(UpdateBadgeMapper.logText("") == "No log.")
        #expect(UpdateBadgeMapper.logText(log).hasPrefix("line 11\n"))
        #expect(UpdateBadgeMapper.logText(log).hasSuffix("line 50"))
    }

    @Test func longListsAreCut() {
        let commits = (1...12).map { UpdateCommit(hash: "\($0)", subject: "change \($0)") }

        let lines = UpdateBadgeMapper.lines(of: commits)

        #expect(lines.count == 11)
        #expect(lines.last == "and 2 more")
    }
}
