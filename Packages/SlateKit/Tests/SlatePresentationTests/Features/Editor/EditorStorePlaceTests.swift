import Foundation
import SlateDomain
import SlateEditor
import SlateTestSupport
import Testing
@testable import SlatePresentation

@MainActor
@Suite struct EditorStorePlaceTests {
    private let harness = StoreHarness()
    private let left = EditorPlace(caret: 30, top: 20)

    private var editor: EditorStore {
        harness.editor
    }

    private func seed() async throws {
        harness.seed("Notes/A.md", id: "a", title: "A", body: "## Plan\n\nAlpha text\n")
        harness.seed("Notes/B.md", id: "b", title: "B", body: "## Plan\n\nBeta text\n")
        try await harness.index()
    }

    private func open(_ id: String) async {
        harness.navigator.select(NoteID(rawValue: id))
        await editor.open(NoteID(rawValue: id))
    }

    private func leaveAAtAPlace() async throws {
        try await seed()
        await open("a")
        editor.readPlace = { self.left }
        await open("b")
        editor.readPlace = { nil }
    }

    @Test func thePlaceIsSavedWhenAnotherNoteOpens() async throws {
        try await leaveAAtAPlace()

        #expect(NotePlaces(store: harness.keyValues).place(for: NoteID(rawValue: "a")) == left)
    }

    @Test func aNoteComesBackToItsPlace() async throws {
        try await leaveAAtAPlace()

        await open("a")

        #expect(editor.placeLink.pendingPlace == left)
    }

    @Test func aNoteWithoutAPlaceAsksForNothing() async throws {
        try await seed()

        await open("a")

        #expect(editor.placeLink.pendingPlace == nil)
    }

    @Test func aSearchResultWinsOverThePlace() async throws {
        try await leaveAAtAPlace()

        harness.events.post(.searchOpened(NoteID(rawValue: "a"), words: ["alpha"]))
        await open("a")

        #expect(editor.placeLink.pendingPlace == nil)
        #expect(editor.bodyFocus?.words == ["alpha"])
    }

    @Test func aSearchResultOnlyInTheTitleKeepsThePlace() async throws {
        try await leaveAAtAPlace()

        harness.events.post(.searchOpened(NoteID(rawValue: "a"), words: ["missing"]))
        await open("a")

        #expect(editor.placeLink.pendingPlace == left)
    }

    @Test func aLinkToAHeadingWinsOverThePlace() async throws {
        try await leaveAAtAPlace()

        await editor.openWikilink("A#Plan")
        await editor.open(NoteID(rawValue: "a"))

        #expect(editor.placeLink.pendingPlace == nil)
        #expect(editor.bodyFocus?.heading == "Plan")
    }

    @Test func aSlateLinkOpensTheNoteAtTheTop() async throws {
        try await leaveAAtAPlace()

        editor.startAtTop(NoteID(rawValue: "a"))
        await open("a")

        #expect(editor.placeLink.pendingPlace == nil)
    }

    @Test func aSlateLinkToTheOpenNoteChangesNothingLater() async throws {
        try await leaveAAtAPlace()
        await open("a")
        await open("b")

        editor.startAtTop(NoteID(rawValue: "b"))
        await open("a")

        #expect(editor.placeLink.pendingPlace == left)
        #expect(editor.startsAtTop == nil)
    }

    @Test func openingAnotherNoteDropsAPlaceNotYetShown() async throws {
        try await leaveAAtAPlace()
        await open("a")

        await open("b")

        #expect(editor.placeLink.pendingPlace == nil)
    }
}
