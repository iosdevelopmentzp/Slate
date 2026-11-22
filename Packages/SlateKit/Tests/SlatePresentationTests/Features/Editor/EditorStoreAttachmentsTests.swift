import Foundation
import SlateDomain
import SlateTestSupport
import Testing
@testable import SlatePresentation

@MainActor
@Suite struct EditorStoreAttachmentsTests {
    private let harness = StoreHarness()

    private var editor: EditorStore {
        harness.editor
    }

    private func open(_ path: String, id: String = "a") async throws {
        harness.seed(path, id: id, title: VaultPath(rawValue: path).stem)
        try await harness.index()
        harness.navigator.select(NoteID(rawValue: id))
        await editor.open(NoteID(rawValue: id))
    }

    @Test func pastedImageIsInsertedAsMarkdown() async throws {
        try await open("Inbox/A.md")

        await editor.pasteImage(Data([1]), fileExtension: "png")

        #expect(editor.insertion == MarkdownInsertion(token: 1, markdown: "![](../_attachments/20270115-110000-paste.png)"))
    }

    @Test func aDroppedNoteFileBecomesALinkToTheNote() async throws {
        try await open("Inbox/A.md")

        await editor.pasteFiles([URL(fileURLWithPath: "/vault/Work/Plans/Trip.md")])

        #expect(editor.insertion == MarkdownInsertion(token: 1, markdown: "[[Trip]]"))
        #expect(harness.spies.attachments.calls.isEmpty)
    }

    @Test func noteLinkTakesOnlyNotesInsideTheNotesFolder() {
        #expect(editor.noteLink(for: URL(fileURLWithPath: "/vault/Work/Trip.md")) == "[[Trip]]")
        #expect(editor.noteLink(for: URL(fileURLWithPath: "/vault/_attachments/Trip.md")) == nil)
        #expect(editor.noteLink(for: URL(fileURLWithPath: "/vault/Work/photo.png")) == nil)
        #expect(editor.noteLink(for: URL(fileURLWithPath: "/elsewhere/Trip.md")) == nil)
    }

    @Test func screenshotHidesThePanelAndInsertsTheImage() async throws {
        try await open("Tasks/A.md")
        var steps: [String] = []
        harness.panelVisibility.hideForCapture = { steps.append("hide") }
        harness.panelVisibility.showAfterCapture = { steps.append("show") }

        await editor.screenshot(.region)

        #expect(steps == ["hide", "show"])
        #expect(editor.insertion?.markdown == "![](../_attachments/20270115-110000-screenshot.png)")
    }

    @Test func aSimulatorScreenshotKeepsTheWindowAndInsertsTheImage() async throws {
        try await open("Tasks/A.md")
        var steps: [String] = []
        harness.panelVisibility.hideForCapture = { steps.append("hide") }

        await editor.screenshot(.simulator)

        #expect(steps.isEmpty)
        #expect(harness.spies.capture.calls == [.simulator])
        #expect(editor.insertion?.markdown == "![](../_attachments/20270115-110000-simulator.png)")
    }

    @Test func markUpOpensTheImageInPreview() async throws {
        try await open("Tasks/A.md")

        await editor.markUp("../_attachments/x.png")

        #expect(harness.spies.workspace.calls == [.markUp(URL(fileURLWithPath: "/vault/_attachments/x.png"))])
    }

    @Test func aChangedImageFileRedrawsTheImages() async throws {
        try await open("Tasks/A.md")
        let before = editor.imageRevision

        harness.events.post(.vaultChanged([VaultPath(rawValue: "_attachments/x.png")]))

        #expect(editor.imageRevision == before + 1)
    }

    @Test func cancelledScreenshotInsertsNothing() async throws {
        try await open("Tasks/A.md")
        harness.spies.capture.producesFile = false

        await editor.screenshot(.window)

        #expect(editor.insertion == nil)
    }

    @Test func anInsertionStaysWithItsNote() async throws {
        try await open("Inbox/A.md")
        await editor.pasteImage(Data([1]), fileExtension: "png")
        #expect(editor.insertion != nil)

        try await open("Inbox/B.md", id: "b")

        #expect(editor.insertion == nil)
    }

    @Test func closingTheNoteDropsItsInsertion() async throws {
        try await open("Inbox/A.md")
        await editor.pasteImage(Data([1]), fileExtension: "png")
        #expect(editor.insertion != nil)

        harness.navigator.select(nil)
        await editor.open(nil)

        #expect(editor.insertion == nil)
    }

    @Test func aScreenshotThatEndsInAnotherNoteGoesToTheEndOfItsOwnNote() async throws {
        harness.seed("Tasks/B.md", id: "b", title: "B")
        try await open("Tasks/A.md")
        let other = try await harness.document(at: VaultPath(rawValue: "Tasks/B.md"))
        let editor = editor
        harness.panelVisibility.hideForCapture = { editor.show(other) }

        await editor.screenshot(.region)

        #expect(editor.insertion == nil)
        #expect(try await harness.document(at: VaultPath(rawValue: "Tasks/A.md")).body.contains("![](../_attachments/20270115-110000-screenshot.png)"))
        #expect(try await harness.document(at: VaultPath(rawValue: "Tasks/B.md")).body.contains("screenshot") == false)
        #expect(harness.toaster.text == "Added to the end of A")
    }

    @Test func aNoteWithoutAnIDGetsItsFileByPath() async throws {
        harness.seed("Tasks/B.md", id: "b", title: "B")
        let path = harness.seed("Tasks/A.md")
        try await harness.index()
        harness.navigator.select(NoteID.forPath(path))
        await editor.open(NoteID.forPath(path))
        let other = try await harness.document(at: VaultPath(rawValue: "Tasks/B.md"))
        let editor = editor
        harness.panelVisibility.hideForCapture = { editor.show(other) }

        await editor.screenshot(.region)

        #expect(try await harness.document(at: path).body.contains("![](../_attachments/20270115-110000-screenshot.png)"))
    }

    @Test func aNoteThatGotAnIDDuringTheScreenshotStillGetsItAtTheCaret() async throws {
        let path = harness.seed("Tasks/A.md")
        try await harness.index()
        harness.navigator.select(NoteID.forPath(path))
        await editor.open(NoteID.forPath(path))
        var saved = try await harness.document(at: path)
        saved.header.id = NoteID(rawValue: "a")
        let editor = editor
        harness.panelVisibility.hideForCapture = { editor.show(saved) }

        await editor.screenshot(.region)

        #expect(editor.insertion?.markdown == "![](../_attachments/20270115-110000-screenshot.png)")
    }

    @Test func linksResolveAgainstTheNoteFolder() async throws {
        try await open("Tasks/A.md")

        #expect(editor.resolveLink("../_attachments/a%20b.png") == URL(fileURLWithPath: "/vault/_attachments/a b.png"))
        #expect(editor.resolveLink("https://example.com") == nil)
    }

    @Test func webLinksOpenInTheBrowser() async throws {
        try await open("Tasks/A.md")

        await editor.openURL("https://example.com/x")

        #expect(harness.spies.workspace.calls == [.open(URL(string: "https://example.com/x")!)])
    }

    @Test func wikilinkSelectsTheNoteWithThatName() async throws {
        harness.seed("Notes/Other.md", id: "b", title: "Other")
        try await open("Tasks/A.md")

        await editor.openWikilink("other#Part")

        #expect(harness.navigator.selectedNote == NoteID(rawValue: "b"))
    }

    @Test func aLinkToASectionOpensTheNoteAtThatHeading() async throws {
        harness.seed("Notes/Other.md", id: "b", title: "Other")
        try await open("Tasks/A.md")

        await editor.openWikilink("Other#Plan")
        await editor.open(NoteID(rawValue: "b"))

        #expect(editor.bodyFocus?.heading == "Plan")
    }

    @Test func aLinkToASectionOfTheSameNoteOnlyMovesToIt() async throws {
        try await open("Tasks/A.md")

        await editor.openWikilink("#Log")

        #expect(editor.bodyFocus?.heading == "Log")
        #expect(harness.navigator.selectedNote == NoteID(rawValue: "a"))
    }

    @Test func wikilinkToAMissingNoteMakesItInTheSameFolder() async throws {
        try await open("Tasks/A.md")

        await editor.openWikilink("Brand new")

        let created = try #require(harness.spies.index.indexed[VaultPath(rawValue: "Tasks/Brand new.md")])
        #expect(created.title == "Brand new")
        #expect(harness.navigator.selectedNote == created.id)
    }

    @Test func wikilinkWithAFolderPrefersThatFolder() async throws {
        harness.seed("Notes/Plan.md", id: "n", title: "Plan")
        harness.seed("Tasks/Plan.md", id: "t", title: "Plan")
        try await open("Inbox/A.md")

        await editor.openWikilink("Notes/Plan")

        #expect(harness.navigator.selectedNote == NoteID(rawValue: "n"))
    }

    @Test func quickLookOpensTheResolvedFile() async throws {
        try await open("Tasks/A.md")

        await editor.attachment("../_attachments/x.png", quickLook: true)

        #expect(harness.spies.workspace.calls == [.quickLook(URL(fileURLWithPath: "/vault/_attachments/x.png"))])
    }

    @Test func saveToDownloadsCopiesTheResolvedFile() async throws {
        try await open("Tasks/A.md")

        await editor.saveToDownloads("../_attachments/x.png")

        #expect(harness.spies.exporter.copied == [URL(fileURLWithPath: "/vault/_attachments/x.png")])
        #expect(harness.toaster.text == "Saved x.png to Downloads")
    }

    @Test func aFailedSaveToDownloadsSaysSo() async throws {
        try await open("Tasks/A.md")
        harness.spies.exporter.copyError = CocoaError(.fileWriteNoPermission)

        await editor.saveToDownloads("../_attachments/x.png")

        #expect(harness.toaster.text == "Cannot save the image to Downloads")
    }
}
