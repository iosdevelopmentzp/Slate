import Foundation
import SlateDomain
import SlateEditor
import SlateMocks
import Testing
@testable import SlatePresentation

@MainActor
@Suite struct NotePlacesTests {
    private let store = InMemoryKeyValueStore()

    private func note(_ id: String) -> NoteID {
        NoteID(rawValue: id)
    }

    @Test func aPlaceSurvivesARestart() {
        NotePlaces(store: store).set(EditorPlace(caret: 40, top: 12), for: note("a"))

        let places = NotePlaces(store: store)

        #expect(places.place(for: note("a")) == EditorPlace(caret: 40, top: 12))
    }

    @Test func anUnknownNoteHasNoPlace() {
        let places = NotePlaces(store: store)
        places.set(EditorPlace(caret: 4, top: 2), for: note("a"))

        #expect(places.place(for: note("b")) == nil)
        #expect(places.place(for: nil) == nil)
    }

    @Test func aNewPlaceReplacesTheOldOne() {
        let places = NotePlaces(store: store)
        places.set(EditorPlace(caret: 4, top: 2), for: note("a"))

        places.set(EditorPlace(caret: 90, top: 70), for: note("a"))

        #expect(NotePlaces(store: store).place(for: note("a")) == EditorPlace(caret: 90, top: 70))
    }

    @Test func theStartOfANoteIsNotKept() {
        let places = NotePlaces(store: store)
        places.set(EditorPlace(caret: 4, top: 2), for: note("a"))

        places.set(.start, for: note("a"))

        #expect(places.place(for: note("a")) == nil)
        #expect(NotePlaces(store: store).place(for: note("a")) == nil)
    }

    @Test func onlyTheNewestPlacesAreKept() {
        let places = NotePlaces(store: store)
        for index in 0...NotePlaces.limit {
            places.set(EditorPlace(caret: index + 1, top: 0), for: note("n\(index)"))
        }

        let read = NotePlaces(store: store)

        #expect(read.place(for: note("n0")) == nil)
        #expect(read.place(for: note("n1")) == EditorPlace(caret: 2, top: 0))
        #expect(read.place(for: note("n\(NotePlaces.limit)")) == EditorPlace(caret: NotePlaces.limit + 1, top: 0))
    }

    @Test func openingANoteAgainMakesItNewest() {
        let places = NotePlaces(store: store)
        places.set(EditorPlace(caret: 1, top: 0), for: note("old"))
        for index in 1..<NotePlaces.limit {
            places.set(EditorPlace(caret: index, top: 0), for: note("n\(index)"))
        }

        places.set(EditorPlace(caret: 1, top: 0), for: note("old"))
        places.set(EditorPlace(caret: 7, top: 0), for: note("new"))

        #expect(places.place(for: note("old")) == EditorPlace(caret: 1, top: 0))
        #expect(places.place(for: note("n1")) == nil)
    }

    @Test func theSamePlaceWritesNothing() {
        let places = NotePlaces(store: store)
        places.set(EditorPlace(caret: 4, top: 2), for: note("a"))
        store.set(nil as Data?, forKey: "editor.notePlaces")

        places.set(EditorPlace(caret: 4, top: 2), for: note("a"))
        places.set(.start, for: note("b"))

        #expect(store.data(forKey: "editor.notePlaces") == nil)
    }
}
