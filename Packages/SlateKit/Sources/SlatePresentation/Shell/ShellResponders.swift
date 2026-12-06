import AppKit

@MainActor
enum ShellResponders {
    static func textInputColumn(in window: NSWindow, geometry: ShellColumnGeometry) -> ShellColumn? {
        guard let textView = window.firstResponder as? NSTextView else { return nil }
        let frame = textView.convert(textView.visibleRect, to: nil)
        return geometry.column(at: frame.midX, isFieldEditor: textView.isFieldEditor)
    }

    static func takeKeys(in window: NSWindow) {
        guard window.firstResponder is NSTextView else { return }
        if let content = window.contentView, window.makeFirstResponder(content) { return }
        window.makeFirstResponder(nil)
    }

    @discardableResult
    static func focus(_ column: ShellColumn, in window: NSWindow, geometry: ShellColumnGeometry) -> Bool {
        let views = pageInputs(in: window, from: geometry.detailX)
        let inputs = views.map(\.input)
        let index = column == .title ? ShellPageInputs.title(in: inputs) ?? ShellPageInputs.text(in: inputs) : ShellPageInputs.text(in: inputs)
        guard let index else { return false }
        return window.makeFirstResponder(views[index].view)
    }

    private static func pageInputs(in window: NSWindow, from detailX: CGFloat) -> [(view: NSView, input: ShellPageInput)] {
        guard let content = window.contentView else { return [] }
        var found: [(view: NSView, input: ShellPageInput)] = []
        collect(in: content, from: detailX, into: &found)
        return found
    }

    private static func collect(in view: NSView, from detailX: CGFloat, into found: inout [(view: NSView, input: ShellPageInput)]) {
        guard view.isHidden == false else { return }
        if let input = input(for: view), input.frame.minX >= detailX {
            found.append((view, input))
        }
        for subview in view.subviews {
            collect(in: subview, from: detailX, into: &found)
        }
    }

    private static func input(for view: NSView) -> ShellPageInput? {
        if let textView = view as? NSTextView, textView.isEditable, textView.isFieldEditor == false {
            return ShellPageInput(frame: textView.convert(textView.visibleRect, to: nil), isTextView: true)
        }
        if let field = view as? NSTextField, field.isEditable, field.isEnabled {
            return ShellPageInput(frame: field.convert(field.bounds, to: nil), isTextView: false)
        }
        return nil
    }
}
