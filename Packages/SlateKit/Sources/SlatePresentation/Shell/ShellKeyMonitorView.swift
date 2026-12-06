import AppKit

final class ShellKeyMonitorView: NSView {
    var onKey: (NSEvent, NSWindow) -> Bool = { _, _ in false }
    var onSettle: (NSWindow) -> Void = { _ in }
    var onAttach: (NSWindow) -> Void = { _ in }
    var onFirstKey: (NSWindow) -> Void = { _ in }
    private var monitor: Any?
    private var keyObserver: NSObjectProtocol?

    override func viewDidMoveToWindow() {
        super.viewDidMoveToWindow()
        if let monitor {
            NSEvent.removeMonitor(monitor)
            self.monitor = nil
        }
        if let keyObserver {
            NotificationCenter.default.removeObserver(keyObserver)
            self.keyObserver = nil
        }
        guard let window else { return }
        onAttach(window)
        keyObserver = NotificationCenter.default.addObserver(forName: NSWindow.didBecomeKeyNotification, object: window, queue: .main) { [weak self] _ in
            MainActor.assumeIsolated {
                self?.firstKey()
            }
        }
        monitor = NSEvent.addLocalMonitorForEvents(matching: [.keyDown, .leftMouseDown]) { [weak self] event in
            guard let self else { return event }
            return handle(event)
        }
    }

    private func firstKey() {
        if let keyObserver {
            NotificationCenter.default.removeObserver(keyObserver)
            self.keyObserver = nil
        }
        guard let window else { return }
        onFirstKey(window)
    }

    private func handle(_ event: NSEvent) -> NSEvent? {
        guard let window, event.window === window else { return event }
        let consumed = event.type == .keyDown && onKey(event, window)
        Task { @MainActor [weak self] in
            guard let self, let window = self.window else { return }
            onSettle(window)
        }
        return consumed ? nil : event
    }
}
