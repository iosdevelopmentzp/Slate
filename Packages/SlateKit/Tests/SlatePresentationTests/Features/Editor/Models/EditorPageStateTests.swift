import Foundation
import Testing
@testable import SlatePresentation

@MainActor
@Suite struct EditorPageStateTests {
    @Test func historyOpensWithItsStartDate() {
        let state = EditorPageState()
        let date = Date(timeIntervalSince1970: 1_800_000_000)

        state.showHistory(since: date)

        #expect(state.showsHistory)
        #expect(state.historySince == date)
    }

    @Test func anotherNoteClosesEverything() {
        let state = EditorPageState()
        state.showHistory(since: .now)
        state.showsLinks = true
        state.asksQuestion = true
        state.showsFileHeader = true

        state.noteChanged()

        #expect(state.showsHistory == false)
        #expect(state.historySince == nil)
        #expect(state.showsLinks == false)
        #expect(state.asksQuestion == false)
        #expect(state.showsFileHeader == false)
    }

    @Test func theFileHeaderIsClosedByDefault() {
        #expect(EditorPageState().showsFileHeader == false)
    }
}
