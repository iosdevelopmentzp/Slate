import AppKit
import SwiftUI

struct EditorCalmWake: ViewModifier {
    @Environment(EditorStore.self) private var editor
    @State private var monitor = EditorCalmMonitor()

    func body(content: Content) -> some View {
        content
            .onChange(of: editor.isPageQuiet) { _, isQuiet in
                guard isQuiet else {
                    monitor.stop()
                    return
                }
                monitor.start { [editor] in editor.calmWake() }
            }
            .onDisappear {
                monitor.stop()
            }
    }
}

@MainActor
private final class EditorCalmMonitor {
    private var token: Any?

    func start(onWake: @escaping @MainActor () -> Void) {
        stop()
        token = NSEvent.addLocalMonitorForEvents(matching: [.mouseMoved, .leftMouseDown, .rightMouseDown, .otherMouseDown, .keyDown]) { event in
            guard event.type != .keyDown || event.modifierFlags.isDisjoint(with: [.command, .control]) == false else { return event }
            MainActor.assumeIsolated { onWake() }
            return event
        }
    }

    func stop() {
        guard let token else { return }
        NSEvent.removeMonitor(token)
        self.token = nil
    }
}
