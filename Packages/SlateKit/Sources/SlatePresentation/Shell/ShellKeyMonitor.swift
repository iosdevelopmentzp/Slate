import AppKit
import SwiftUI

struct ShellKeyMonitor: NSViewRepresentable {
    let onKey: (NSEvent, NSWindow) -> Bool
    let onSettle: (NSWindow) -> Void
    let onAttach: (NSWindow) -> Void
    let onFirstKey: (NSWindow) -> Void

    func makeNSView(context: Context) -> ShellKeyMonitorView {
        let view = ShellKeyMonitorView()
        update(view)
        return view
    }

    func updateNSView(_ view: ShellKeyMonitorView, context: Context) {
        update(view)
    }

    private func update(_ view: ShellKeyMonitorView) {
        view.onKey = onKey
        view.onSettle = onSettle
        view.onAttach = onAttach
        view.onFirstKey = onFirstKey
    }
}
