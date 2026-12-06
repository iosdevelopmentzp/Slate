import AppKit
import SwiftUI

struct SearchFieldEditor: NSViewRepresentable {
    let prompt: String
    @Binding var text: String
    let accessibilityLabel: String
    let focusRequest: Int
    let onFocusChange: (Bool) -> Void
    let commands: SearchFieldCommands

    func makeCoordinator() -> Coordinator {
        Coordinator(parent: self)
    }

    func makeNSView(context: Context) -> SearchFieldTextField {
        let field = SearchFieldTextField()
        field.isBordered = false
        field.drawsBackground = false
        field.focusRingType = .none
        field.font = .systemFont(ofSize: NSFont.systemFontSize)
        field.lineBreakMode = .byTruncatingTail
        field.usesSingleLineMode = true
        field.cell?.isScrollable = true
        field.cell?.wraps = false
        field.placeholderString = prompt
        field.stringValue = text
        field.delegate = context.coordinator
        field.onFocus = { [weak coordinator = context.coordinator] in
            guard let coordinator else { return }
            coordinator.parent.onFocusChange(true)
        }
        field.setAccessibilityLabel(accessibilityLabel)
        field.setContentHuggingPriority(.defaultLow, for: .horizontal)
        field.setContentCompressionResistancePriority(.defaultLow, for: .horizontal)
        return field
    }

    func updateNSView(_ field: SearchFieldTextField, context: Context) {
        context.coordinator.parent = self
        if field.stringValue != text {
            field.stringValue = text
        }
        if field.placeholderString != prompt {
            field.placeholderString = prompt
        }
        guard context.coordinator.focusRequest != focusRequest else { return }
        context.coordinator.focusRequest = focusRequest
        DispatchQueue.main.async {
            field.window?.makeFirstResponder(field)
        }
    }

    final class Coordinator: NSObject, NSTextFieldDelegate {
        var parent: SearchFieldEditor
        var focusRequest: Int

        init(parent: SearchFieldEditor) {
            self.parent = parent
            focusRequest = parent.focusRequest
        }

        func controlTextDidChange(_ notification: Notification) {
            guard let field = notification.object as? NSTextField else { return }
            parent.text = field.stringValue
        }

        func controlTextDidEndEditing(_ notification: Notification) {
            parent.onFocusChange(false)
        }

        func control(_ control: NSControl, textView: NSTextView, doCommandBy selector: Selector) -> Bool {
            switch selector {
            case #selector(NSResponder.moveUp(_:)):
                parent.commands.onMove(-1)
            case #selector(NSResponder.moveDown(_:)):
                parent.commands.onMove(1)
            case #selector(NSResponder.insertNewline(_:)):
                parent.commands.onSubmit()
            case #selector(NSResponder.cancelOperation(_:)):
                parent.commands.onCancel()
                control.window?.makeFirstResponder(nil)
            default:
                return false
            }
            return true
        }
    }
}
