import Foundation
import Testing
@testable import SlatePresentation

@MainActor
@Suite struct SaveIndicatorMapperTests {
    @Test func aSavedNoteShowsNothing() {
        #expect(SaveIndicatorMapper.text(for: .saved(.now), isSlow: true) == nil)
        #expect(SaveIndicatorMapper.text(for: .idle, isSlow: true) == nil)
    }

    @Test func aQuickSaveShowsNothing() {
        #expect(SaveIndicatorMapper.text(for: .saving, isSlow: false) == nil)
    }

    @Test func aSaveThatTakesMoreThanASecondSaysSaving() {
        #expect(SaveIndicatorMapper.slowSave == .seconds(1))
        #expect(SaveIndicatorMapper.text(for: .saving, isSlow: true) == "Saving…")
    }

    @Test func aFailedSaveLeavesTheToolbarToTheBanner() {
        #expect(SaveIndicatorMapper.text(for: .failed("disk full"), isSlow: true) == nil)
        #expect(EditorBannerPolicy.banner(saveState: .failed("disk full"), hasConflict: false, recoveredAt: nil, agentChangedAt: nil) == .saveFailed)
    }

    @Test func onlyASaveCountsAsSaving() {
        #expect(SaveIndicatorMapper.isSaving(.saving))
        #expect(SaveIndicatorMapper.isSaving(.saved(.now)) == false)
        #expect(SaveIndicatorMapper.isSaving(.failed("x")) == false)
    }
}
