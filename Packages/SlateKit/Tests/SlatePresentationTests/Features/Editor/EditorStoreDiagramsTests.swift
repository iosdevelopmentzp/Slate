import Foundation
import SlateDomain
import SlateTestSupport
import Testing
@testable import SlatePresentation

@MainActor
@Suite struct EditorStoreDiagramsTests {
    private let harness = StoreHarness()

    private func open() async throws {
        harness.seed("Tasks/Plan.md", id: "a", title: "Plan")
        try await harness.index()
        harness.navigator.select(NoteID(rawValue: "a"))
        await harness.editor.open(NoteID(rawValue: "a"))
    }

    @Test func quickLookShowsTheDiagramAsAPDF() async throws {
        try await open()

        await harness.editor.openDiagram(Data([1, 2]), quickLook: true)

        #expect(harness.spies.exporter.saved["tmp/Plan diagram.pdf"] == Data([1, 2]))
        #expect(harness.spies.workspace.calls == [.quickLook(URL(fileURLWithPath: "/tmp/Plan diagram.pdf"))])
    }

    @Test func openShowsTheDiagramInTheDefaultApp() async throws {
        try await open()

        await harness.editor.openDiagram(Data([1]), quickLook: false)

        #expect(harness.spies.workspace.calls == [.open(URL(fileURLWithPath: "/tmp/Plan diagram.pdf"))])
    }

    @Test func saveToDownloadsKeepsAPNGNamedAfterTheNote() async throws {
        try await open()

        await harness.editor.saveDiagram(Data([3]))

        #expect(harness.spies.exporter.saved["Plan diagram.png"] == Data([3]))
        #expect(harness.toaster.text == "Saved Plan diagram.png to Downloads")
    }
}
