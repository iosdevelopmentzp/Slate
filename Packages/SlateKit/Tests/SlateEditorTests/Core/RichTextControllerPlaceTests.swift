import AppKit
import SwiftUI
import Testing
@testable import SlateEditor

@MainActor
@Suite struct RichTextControllerPlaceTests {
    private let markdown = (1...300).map { "Paragraph number \($0) with some words in it." }.joined(separator: "\n\n")

    private func location(of needle: String, in harness: EditorHarness) -> Int {
        (harness.text as NSString).range(of: needle).location
    }

    private func settle(_ harness: EditorHarness) async {
        await Task.yield()
        await Task.yield()
        harness.layout()
    }

    @Test func aNewNoteStartsAtTheTop() {
        let harness = EditorHarness(markdown: markdown)

        #expect(harness.controller.place == .start)
    }

    @Test func thePlaceNamesTheCaretAndTheFirstLineOnScreen() {
        let harness = EditorHarness(markdown: markdown)
        let line = location(of: "Paragraph number 120 ", in: harness)
        harness.select(line + 5)

        harness.controller.scroll(toLine: line)
        harness.layout()

        #expect(harness.controller.place == EditorPlace(caret: line + 5, top: line))
    }

    @Test func theCaretAndTheScrollComeBack() async {
        let first = EditorHarness(markdown: markdown)
        let line = location(of: "Paragraph number 200 ", in: first)
        first.select(line + 3)
        first.controller.scroll(toLine: line)
        first.layout()
        let place = first.controller.place

        let second = EditorHarness(markdown: markdown)
        second.controller.restore(place)
        await settle(second)

        #expect(second.textView.selectedRange() == NSRange(location: line + 3, length: 0))
        #expect(first.textView.visibleRect.minY > 1_000)
        #expect(second.controller.place.top == line)
        #expect(abs(second.textView.visibleRect.minY - first.textView.visibleRect.minY) < 1)
    }

    @Test func aPlacePastTheEndOfAShorterTextIsSafe() async {
        let harness = EditorHarness(markdown: "Short note\n\nTwo lines")
        let length = harness.controller.storage.length

        harness.controller.restore(EditorPlace(caret: 50_000, top: 40_000))
        await settle(harness)

        #expect(harness.textView.selectedRange() == NSRange(location: length, length: 0))
    }

    @Test func theLinkWaitsForTheTextOfItsNote() async {
        let harness = EditorHarness(markdown: "Old note")
        let link = EditorPlaceLink()
        link.controller = harness.controller
        let place = EditorPlace(caret: 7, top: 0)

        link.restore(place, in: "New note text")
        #expect(link.pendingPlace == place)
        harness.controller.setMarkdown("New note text")
        harness.controller.takePlace(from: link)

        #expect(link.pendingPlace == nil)
        #expect(harness.textView.selectedRange() == NSRange(location: 7, length: 0))
    }

    @Test func theLinkDropsAPlaceForOtherText() {
        let harness = EditorHarness(markdown: "Old note")
        let link = EditorPlaceLink()
        link.controller = harness.controller

        link.restore(EditorPlace(caret: 5, top: 0), in: "Another note")
        harness.controller.setMarkdown("Third note")
        harness.controller.takePlace(from: link)

        #expect(link.pendingPlace == nil)
        #expect(harness.textView.selectedRange() == NSRange(location: 0, length: 0))
    }

    @Test func theLinkMovesAtOnceWhenTheTextIsAlreadyShown() {
        let harness = EditorHarness(markdown: "Same text here")
        let link = EditorPlaceLink()
        link.controller = harness.controller

        link.restore(EditorPlace(caret: 5, top: 0), in: "Same text here")

        #expect(link.pendingPlace == nil)
        #expect(harness.textView.selectedRange() == NSRange(location: 5, length: 0))
    }

    @Test func theEditorViewTakesThePlaceFromTheEnvironment() throws {
        let commands = EditorCommands()
        let link = EditorPlaceLink()
        link.restore(EditorPlace(caret: 4, top: 0), in: "Some note")
        let window = NSWindow(contentRect: NSRect(x: 0, y: 0, width: 800, height: 600), styleMask: [.titled], backing: .buffered, defer: false)
        window.isReleasedWhenClosed = false
        window.contentView = NSHostingView(rootView: RichTextEditorView(markdown: .constant("Some note"), configuration: .standard, commands: commands)
            .environment(\.editorPlaceLink, link))
        window.contentView?.layoutSubtreeIfNeeded()

        let controller = try #require(commands.controller)
        #expect(link.place == controller.place)
        #expect(controller.textView.selectedRange() == NSRange(location: 4, length: 0))
    }
}
