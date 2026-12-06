import Foundation
import SlateDomain
import SlateTestSupport
import Testing
@testable import SlatePresentation

@MainActor
@Suite struct CaptureStoreTests {
    private let harness = StoreHarness()

    private var capture: CaptureStore {
        harness.capture
    }

    @Test func savingMakesANoteAndClearsTheDraft() async throws {
        capture.text = "Engine delegate must be weak\nand the other one"

        let document = try #require(await capture.save())

        #expect(document.path == VaultPath(rawValue: "Inbox/Engine delegate must be weak.md"))
        #expect(capture.text.isEmpty)
        #expect(capture.notice == .saved(folder: "Inbox"))
        #expect(capture.notice?.text == "Saved to Inbox")
        #expect(harness.posted.contains(.indexUpdated))
        #expect(harness.navigator.selectedNote == nil)
    }

    @Test func aTicketKeyStaysAPlainNote() async throws {
        capture.text = "ABC-2324 Profile screen leaks memory"

        let document = try #require(await capture.save())

        #expect(document.path.space == SpaceName(rawValue: "Inbox"))
        #expect(document.header.type == NoteType.defaultName)
    }

    @Test func openSelectsTheNote() async throws {
        capture.text = "Look later"

        let document = try #require(await capture.save(select: true))

        #expect(harness.navigator.selectedNote == document.id)
        #expect(capture.notice == nil)
    }

    @Test func aFailedSaveKeepsTheTextAndSaysSo() async {
        harness.spies.files.writeError = .scripted("disk full")
        capture.text = "Call the bank"

        #expect(await capture.save() == nil)

        #expect(capture.text == "Call the bank")
        #expect(capture.notice == .failed)
        #expect(capture.canSave)
        #expect(harness.activity.events.first?.outcome == .failure)
    }

    @Test func aSaveAfterAFailureShowsTheSavedSign() async throws {
        harness.spies.files.writeError = .scripted("disk full")
        capture.text = "Call the bank"
        await capture.save()
        harness.spies.files.writeError = nil

        try #require(await capture.save())

        #expect(capture.notice == .saved(folder: "Inbox"))
    }

    @Test func openingAgainWithKeptTextSaysDraftKept() {
        capture.text = "Half a thought"

        capture.prepare()

        #expect(capture.notice == .draftKept)
    }

    @Test func openingAgainWithAKeptAttachmentSaysDraftKept() {
        capture.attach([.file(URL(fileURLWithPath: "/tmp/a.pdf"))])

        capture.prepare()

        #expect(capture.notice == .draftKept)
    }

    @Test func openingEmptyAfterASaveShowsNoNotice() async throws {
        capture.text = "Done"
        try #require(await capture.save())

        capture.prepare()

        #expect(capture.notice == nil)
    }

    @Test func openingEmptyHasNoNotice() {
        capture.text = "  "

        capture.prepare()

        #expect(capture.notice == nil)
    }

    @Test func theChosenFolderIsUsed() async throws {
        capture.text = "Idea"
        capture.space = SpaceName(rawValue: "Notes")

        let document = try #require(await capture.save())

        #expect(document.path.space == SpaceName(rawValue: "Notes"))
    }

    @Test func emptyTextIsNotSaved() async {
        capture.text = "   "

        #expect(capture.canSave == false)
        #expect(await capture.save() == nil)
    }

    @Test func prepareAsksForFocus() {
        let before = capture.focusToken

        capture.prepare()

        #expect(capture.focusToken == before + 1)
    }

    @Test func anAttachedImageAloneCanBeSavedAndIsClearedAfter() async throws {
        #expect(capture.canSave == false)

        capture.attach([.image(Data([1]), fileExtension: "png")])
        capture.attach([.image(Data([1]), fileExtension: "png")])

        #expect(capture.attachments.count == 1)
        #expect(capture.canSave)
        let document = try #require(await capture.save())
        #expect(document.body.contains("paste.png"))
        #expect(capture.attachments.isEmpty)
    }

    @Test func removeAttachmentTakesOneOut() {
        let first = CaptureAttachment.file(URL(fileURLWithPath: "/tmp/a.pdf"))
        let second = CaptureAttachment.file(URL(fileURLWithPath: "/tmp/b.pdf"))
        capture.attach([first, second])

        capture.removeAttachment(at: 0)
        capture.removeAttachment(at: 5)

        #expect(capture.attachments == [second])
    }
}
