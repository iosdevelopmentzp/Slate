import Foundation
import SlateDomain
import SlateMocks
import Testing
@testable import SlatePresentation

@MainActor
@Suite struct WideNotesTests {
    @Test func aNoteIsNotWideUntilItIsSwitched() {
        let wide = WideNotes(store: InMemoryKeyValueStore())

        #expect(wide.isWide(NoteID(rawValue: "a")) == false)
        #expect(wide.isWide(nil) == false)
    }

    @Test func toggleSwitchesOnlyThatNote() {
        let wide = WideNotes(store: InMemoryKeyValueStore())

        wide.toggle(NoteID(rawValue: "a"))

        #expect(wide.isWide(NoteID(rawValue: "a")))
        #expect(wide.isWide(NoteID(rawValue: "b")) == false)
    }

    @Test func aSecondToggleForgetsTheNote() {
        let store = InMemoryKeyValueStore()
        let wide = WideNotes(store: store)
        wide.toggle(NoteID(rawValue: "a"))

        wide.toggle(NoteID(rawValue: "a"))

        #expect(wide.isWide(NoteID(rawValue: "a")) == false)
        #expect(store.decode([String].self, forKey: "editor.wideNotes") == [])
    }

    @Test func wideNotesSurviveARestart() {
        let store = InMemoryKeyValueStore()
        let first = WideNotes(store: store)
        first.toggle(NoteID(rawValue: "b"))
        first.toggle(NoteID(rawValue: "a"))

        let wide = WideNotes(store: store)

        #expect(wide.isWide(NoteID(rawValue: "a")))
        #expect(wide.isWide(NoteID(rawValue: "b")))
        #expect(wide.isWide(NoteID(rawValue: "c")) == false)
        #expect(store.decode([String].self, forKey: "editor.wideNotes") == ["a", "b"])
    }

    @Test func toggleWithoutANoteChangesNothing() {
        let store = InMemoryKeyValueStore()
        let wide = WideNotes(store: store)

        wide.toggle(nil)

        #expect(store.decode([String].self, forKey: "editor.wideNotes") == nil)
    }
}
