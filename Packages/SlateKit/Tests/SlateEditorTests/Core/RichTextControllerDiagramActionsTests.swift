import AppKit
import Testing
@testable import SlateEditor

@MainActor
@Suite struct RichTextControllerDiagramActionsTests {
    static let note = "Intro\n\n```mermaid\nflowchart LR\n  A --> B\n```\n\nEnd\n"

    private func codeLocation(in harness: EditorHarness) -> Int {
        (harness.text as NSString).range(of: "flowchart").location
    }

    private func diagramPoint(in harness: EditorHarness) throws -> CGPoint {
        let layout = try #require(harness.textView.textLayoutManager)
        let start = try #require(layout.location(layout.documentRange.location, offsetBy: codeLocation(in: harness)))
        let fragment = try #require(layout.textLayoutFragment(for: start) as? RichLayoutFragment)
        let origin = harness.textView.textContainerOrigin
        let frame = fragment.layoutFragmentFrame
        let rect = fragment.diagramRect.offsetBy(dx: frame.minX + origin.x, dy: frame.minY + origin.y)
        return CGPoint(x: rect.midX, y: rect.maxY - DiagramLayout.padding - 10)
    }

    private func textPoint(of needle: String, in harness: EditorHarness) throws -> CGPoint {
        let window = try #require(harness.textView.window)
        let range = (harness.text as NSString).range(of: needle)
        let screen = harness.textView.firstRect(forCharacterRange: NSRange(location: range.location, length: 1), actualRange: nil)
        let rect = harness.textView.convert(window.convertFromScreen(screen), from: nil)
        return CGPoint(x: rect.midX, y: rect.midY)
    }

    private func waitForExport(_ exports: () -> [(DiagramExport, AttachmentAction)]) async {
        for _ in 0..<100 where exports().isEmpty {
            try? await Task.sleep(for: .milliseconds(10))
        }
    }

    @Test func aRightClickOnTheDiagramGivesItsMenu() async throws {
        let harness = EditorHarness(markdown: Self.note)
        await harness.waitForDiagrams()

        let menu = try #require(harness.controller.diagramMenu(at: try diagramPoint(in: harness)))

        #expect(menu.items.map(\.title) == ["Quick Look", "Open", "Copy Image", "Save to Downloads"])
        #expect(harness.controller.diagramMenu(at: try textPoint(of: "Intro", in: harness)) == nil)
    }

    @Test func aMenuItemSendsALightPictureOfTheDiagram() async throws {
        var themes: [Bool] = []
        let harness = EditorHarness(markdown: Self.note, drawDiagram: { _, dark in
            themes.append(dark)
            return EditorHarness.diagramPicture()
        })
        await harness.waitForDiagrams()
        var exports: [(DiagramExport, AttachmentAction)] = []
        harness.controller.handlers.diagram = { exports.append(($0, $1)) }
        let menu = try #require(harness.controller.diagramMenu(at: try diagramPoint(in: harness)))
        let save = try #require(menu.items.first { $0.title == "Save to Downloads" })

        harness.textView.slateDiagramAction(save)
        await waitForExport { exports }

        #expect(exports.map(\.1) == [.saveToDownloads])
        #expect(exports.first?.0.png.starts(with: [0x89, 0x50, 0x4E, 0x47]) == true)
        #expect(themes.contains(false))
    }

    @Test func aDoubleClickOnTheDiagramOpensQuickLook() async throws {
        let harness = EditorHarness(markdown: Self.note)
        await harness.waitForDiagrams()
        var exports: [(DiagramExport, AttachmentAction)] = []
        harness.controller.handlers.diagram = { exports.append(($0, $1)) }
        let point = harness.textView.convert(try diagramPoint(in: harness), to: nil)
        let event = try #require(NSEvent.mouseEvent(with: .leftMouseDown, location: point, modifierFlags: [], timestamp: 0, windowNumber: harness.window.windowNumber, context: nil, eventNumber: 1, clickCount: 2, pressure: 1))

        #expect(harness.controller.handleMouseDown(event))
        await waitForExport { exports }

        #expect(exports.map(\.1) == [.quickLook])
    }

    @Test func hoverOnTheDiagramShowsQuickLookAndSave() async throws {
        let harness = EditorHarness(markdown: Self.note)
        await harness.waitForDiagrams()
        var exports: [(DiagramExport, AttachmentAction)] = []
        harness.controller.handlers.diagram = { exports.append(($0, $1)) }

        harness.controller.hoverCode(at: try diagramPoint(in: harness))
        harness.controller.diagramZoomButton.performClick(nil)
        await waitForExport { exports }

        #expect(harness.controller.diagramZoomButton.isHidden == false)
        #expect(harness.controller.diagramSaveButton.isHidden == false)
        #expect(harness.controller.diagramSaveButton.frame.maxX < harness.controller.diagramZoomButton.frame.minX)
        #expect(harness.controller.diagramZoomButton.frame.maxX < harness.controller.codeCopyButton.frame.minX)
        #expect(exports.map(\.1) == [.quickLook])

        harness.controller.hoverCode(at: try textPoint(of: "Intro", in: harness))

        #expect(harness.controller.diagramZoomButton.isHidden)
        #expect(harness.controller.diagramSaveButton.isHidden)
    }

    @Test func aDiagramThatCannotBeDrawnInLightSaysSo() async throws {
        let harness = EditorHarness(markdown: Self.note, drawDiagram: { _, dark in
            dark ? EditorHarness.diagramPicture() : DiagramPicture(image: nil, size: .zero, error: "Parse error")
        })
        harness.window.appearance = NSAppearance(named: .darkAqua)
        harness.controller.diagramsChangedLook()
        await harness.waitForDiagrams()
        var notices: [String] = []
        harness.controller.handlers.notice = { notices.append($0) }

        harness.controller.performDiagramAction(.open, at: codeLocation(in: harness))
        for _ in 0..<100 where notices.isEmpty {
            try? await Task.sleep(for: .milliseconds(10))
        }

        #expect(notices == [RichTextController.diagramNotDrawn])
    }
}
