import Foundation
import Testing
@testable import SlatePresentation

@MainActor
@Suite struct EditorBannerPolicyTests {
    private let date = Date(timeIntervalSince1970: 1_800_000_000)

    @Test func nothingToSayShowsNoBanner() {
        #expect(EditorBannerPolicy.banner(saveState: .saved(date), hasConflict: false, recoveredAt: nil, agentChangedAt: nil) == nil)
        #expect(EditorBannerPolicy.banner(saveState: .saving, hasConflict: false, recoveredAt: nil, agentChangedAt: nil) == nil)
    }

    @Test func aFailedSaveWinsOverEverything() {
        #expect(EditorBannerPolicy.banner(saveState: .failed("disk full"), hasConflict: true, recoveredAt: date, agentChangedAt: date) == .saveFailed)
    }

    @Test func aChangeOnDiskWinsOverRecoveredTextAndAnAgent() {
        #expect(EditorBannerPolicy.banner(saveState: .idle, hasConflict: true, recoveredAt: date, agentChangedAt: date) == .changedOnDisk)
    }

    @Test func recoveredTextWinsOverAnAgent() {
        #expect(EditorBannerPolicy.banner(saveState: .idle, hasConflict: false, recoveredAt: date, agentChangedAt: date.addingTimeInterval(5)) == .recovered(savedAt: date))
    }

    @Test func anAgentChangeShowsLast() {
        #expect(EditorBannerPolicy.banner(saveState: .idle, hasConflict: false, recoveredAt: nil, agentChangedAt: date) == .agentChanged(at: date))
    }
}
