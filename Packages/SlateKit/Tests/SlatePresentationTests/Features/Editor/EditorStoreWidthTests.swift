import Foundation
import SlateDomain
import SlateTestSupport
import Testing
@testable import SlatePresentation

@MainActor
@Suite struct EditorStoreWidthTests {
    private let harness = StoreHarness()

    private func open(_ path: String, id: String) async throws {
        let vaultPath = harness.seed(path, id: id, title: nil, body: "Text\n")
        try await harness.index()
        let summary = try #require(try await harness.ports.index.summaries(space: nil).first { $0.path == vaultPath })
        harness.navigator.select(summary.id)
        await harness.editor.open(summary.id)
    }

    @Test func fullWidthIsRememberedPerNote() async throws {
        try await open("Inbox/A.md", id: "a")
        #expect(harness.editor.isWide == false)
        harness.editor.toggleWide()
        #expect(harness.editor.isWide)

        try await open("Inbox/B.md", id: "b")
        #expect(harness.editor.isWide == false)

        try await open("Inbox/A.md", id: "a")
        #expect(harness.editor.isWide)
    }

    @Test func aSecondToggleGoesBackToTheNormalWidth() async throws {
        try await open("Inbox/A.md", id: "a")
        harness.editor.toggleWide()

        harness.editor.toggleWide()

        #expect(harness.editor.isWide == false)
    }

    @Test func aNewStoreReadsTheStateBack() async throws {
        try await open("Inbox/A.md", id: "a")
        harness.editor.toggleWide()

        let wide = WideNotes(store: harness.keyValues)

        #expect(wide.isWide(NoteID(rawValue: "a")))
        #expect(wide.isWide(NoteID(rawValue: "b")) == false)
    }

    @Test func toggleWithoutANoteChangesNothing() {
        harness.editor.toggleWide()

        #expect(harness.editor.isWide == false)
        #expect(harness.keyValues.decode([String].self, forKey: "editor.wideNotes") == nil)
    }
}
