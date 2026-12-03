import AppKit
import Testing
@testable import SlateEditor

final class EditorHarness {
    let controller: RichTextController
    let window: NSWindow
    let commands = EditorCommands()
    private(set) var published: [String] = []

    init(
        markdown: String = "",
        configuration: EditorConfiguration = .standard,
        resolveImage: @escaping (String) -> URL? = { _ in nil },
        drawDiagram: @escaping (String, Bool) async -> DiagramPicture = { _, _ in EditorHarness.diagramPicture() }
    ) {
        controller = RichTextController(configuration: configuration, diagrams: DiagramCache(render: drawDiagram))
        controller.handlers = EditorHandlers(resolveImage: resolveImage)
        window = NSWindow(contentRect: NSRect(x: 0, y: 0, width: 800, height: 600), styleMask: [.titled], backing: .buffered, defer: false)
        window.isReleasedWhenClosed = false
        controller.scrollView.frame = NSRect(x: 0, y: 0, width: 800, height: 600)
        window.contentView = controller.scrollView
        controller.textView.frame = NSRect(x: 0, y: 0, width: 800, height: 600)
        controller.commands = commands
        controller.onMarkdownChange = { [weak self] value in self?.published.append(value) }
        controller.setMarkdown(markdown)
        window.makeFirstResponder(controller.textView)
        layout()
    }

    var textView: RichTextView { controller.textView }

    var markdown: String {
        controller.flush()
        return controller.markdown
    }

    var text: String { controller.storage.string }

    func layout() {
        controller.textView.textLayoutManager?.textViewportLayoutController.layoutViewport()
        hostTables()
        controller.textView.displayIfNeeded()
    }

    private func hostTables() {
        controller.storage.enumerateAttribute(.attachment, in: NSRange(location: 0, length: controller.storage.length)) { value, _, _ in
            guard let table = value as? TableAttachment, table.loadedView?.superview == nil else { return }
            let view = table.view()
            view.frame = table.bounds(in: textView.textContainer, proposed: textView.bounds)
            textView.addSubview(view)
        }
    }

    func select(_ location: Int, _ length: Int = 0) {
        textView.setSelectedRange(NSRange(location: location, length: length))
    }

    func caret(after needle: String) {
        let range = (text as NSString).range(of: needle)
        select(NSMaxRange(range))
    }

    func selectText(_ needle: String) {
        let range = (text as NSString).range(of: needle)
        select(range.location, range.length)
    }

    func type(_ string: String) {
        for character in string {
            if character == "\n" {
                textView.doCommand(by: #selector(NSResponder.insertNewline(_:)))
            } else {
                textView.insertText(String(character), replacementRange: textView.selectedRange())
            }
        }
        layout()
    }

    func undoStep(_ body: () -> Void) {
        let undo = controller.undoManager
        undo.groupsByEvent = false
        undo.beginUndoGrouping()
        body()
        undo.endUndoGrouping()
    }

    func command(_ selector: Selector) {
        textView.doCommand(by: selector)
        layout()
    }

    func block(at location: Int) -> BlockAttributes {
        controller.block(at: location)
    }

    func font(at location: Int) -> NSFont? {
        controller.storage.attribute(.font, at: location, effectiveRange: nil) as? NSFont
    }

    func table(at index: Int = 0) -> TableAttachment? {
        var tables: [TableAttachment] = []
        controller.storage.enumerateAttribute(.attachment, in: NSRange(location: 0, length: controller.storage.length)) { value, _, _ in
            if let table = value as? TableAttachment { tables.append(table) }
        }
        return index < tables.count ? tables[index] : nil
    }

    static func diagramPicture(size: CGSize = CGSize(width: 200, height: 100)) -> DiagramPicture {
        let pdf = diagramPDF(size: size)
        return DiagramPicture(image: MermaidRenderer.image(fromPDF: pdf, size: size), size: size, pdf: pdf)
    }

    static func diagramPDF(size: CGSize) -> Data {
        let data = NSMutableData()
        var box = CGRect(origin: .zero, size: size)
        guard let consumer = CGDataConsumer(data: data as CFMutableData), let context = CGContext(consumer: consumer, mediaBox: &box, nil) else { return Data() }
        context.beginPDFPage(nil)
        context.setFillColor(NSColor.systemBlue.cgColor)
        context.fill(CGRect(x: 10, y: 10, width: size.width - 20, height: size.height - 20))
        context.endPDFPage()
        context.closePDF()
        return data as Data
    }

    func waitForDiagrams() async {
        for _ in 0..<100 {
            if controller.diagrams.task == nil, controller.diagramParagraphs().allSatisfy({ controller.storage.attribute(.slateDiagram, at: $0.location, effectiveRange: nil) != nil }) { break }
            try? await Task.sleep(for: .milliseconds(20))
        }
        layout()
    }

    static func fixture(_ name: String) throws -> String {
        let url = try #require(Bundle.module.url(forResource: name, withExtension: "md", subdirectory: "Fixtures"))
        return try String(contentsOf: url, encoding: .utf8)
    }
}
