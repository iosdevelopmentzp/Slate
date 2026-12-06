import Foundation
import SlateDomain
import SlateMocks
import Testing
@testable import SlatePresentation

@MainActor
@Suite struct EditorCalmTests {
    private let start = Date(timeIntervalSince1970: 1_800_000_000)
    private let store = InMemoryKeyValueStore()

    private func type(_ calm: EditorCalm, every step: TimeInterval, for seconds: TimeInterval) {
        for offset in stride(from: 0, through: seconds, by: step) {
            calm.typed(at: start.addingTimeInterval(offset))
        }
    }

    @Test func isOnWithoutAValue() {
        #expect(EditorCalm.isOn(stored: nil))
        #expect(EditorCalm(store: store).isOn)
    }

    @Test func aStoredNoTurnsItOff() {
        #expect(EditorCalm.isOn(stored: "0") == false)
        #expect(EditorCalm.isOn(stored: "false") == false)
        #expect(EditorCalm.isOn(stored: "NO") == false)
        #expect(EditorCalm.isOn(stored: "1"))
        #expect(EditorCalm.isOn(stored: "YES"))
    }

    @Test func twoSecondsOfTypingMakeThePageQuiet() {
        let calm = EditorCalm(store: store)

        type(calm, every: 0.2, for: 1.8)
        #expect(calm.isQuiet == false)

        calm.typed(at: start.addingTimeInterval(2))
        #expect(calm.isQuiet)
    }

    @Test func aPauseStartsTheTypingAgain() {
        let calm = EditorCalm(store: store)
        type(calm, every: 0.2, for: 1.6)

        calm.typed(at: start.addingTimeInterval(1.6 + EditorCalm.typingPause + 0.1))
        calm.typed(at: start.addingTimeInterval(3.5))

        #expect(calm.isQuiet == false)
    }

    @Test func aWakeBringsTheBarsBackAndStartsOver() {
        let calm = EditorCalm(store: store)
        type(calm, every: 0.2, for: 2)

        calm.wake()
        #expect(calm.isQuiet == false)

        calm.typed(at: start.addingTimeInterval(2.2))
        #expect(calm.isQuiet == false)
    }

    @Test func theHeaderFoldsAndComesBack() {
        let calm = EditorCalm(store: store)

        calm.fold(true)
        #expect(calm.isFolded)

        calm.fold(false)
        #expect(calm.isFolded == false)
    }

    @Test func offNeverFoldsAndNeverGoesQuiet() {
        store.set("0", forKey: "editor.calmPage")
        let calm = EditorCalm(store: store)

        type(calm, every: 0.2, for: 5)
        calm.fold(true)

        #expect(calm.isOn == false)
        #expect(calm.isQuiet == false)
        #expect(calm.isFolded == false)
    }
}
