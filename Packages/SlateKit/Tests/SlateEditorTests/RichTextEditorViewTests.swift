import AppKit
import SwiftUI
import Testing
@testable import SlateEditor

@MainActor
@Suite struct RichTextEditorViewTests {
    private let commands = EditorCommands()
    private let window = NSWindow(contentRect: NSRect(x: 0, y: 0, width: 800, height: 600), styleMask: [.titled], backing: .buffered, defer: false)

    private func show(_ markdown: String, insertion: EditorInsertion?) -> RichTextController? {
        window.isReleasedWhenClosed = false
        window.contentView = NSHostingView(rootView: RichTextEditorView(
            markdown: .constant(markdown),
            configuration: .standard,
            commands: commands,
            insertion: insertion
        ))
        window.contentView?.layoutSubtreeIfNeeded()
        return commands.controller
    }

    @Test func aNewEditorSkipsAnInsertionMadeBeforeIt() throws {
        let controller = try #require(show("New note", insertion: EditorInsertion(token: 3, markdown: "[report.pdf](../_attachments/report.pdf)")))

        #expect(controller.storage.string == "New note")
    }

    @Test func aNewEditorTakesTheNextInsertion() throws {
        let controller = try #require(show("New note", insertion: EditorInsertion(token: 3, markdown: "Old")))

        controller.apply(insertion: EditorInsertion(token: 4, markdown: "Added"))

        #expect(controller.storage.string.contains("Added"))
        #expect(controller.storage.string.contains("Old") == false)
    }
}
