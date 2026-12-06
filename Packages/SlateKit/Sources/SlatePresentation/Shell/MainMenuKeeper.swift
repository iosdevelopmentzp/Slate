import AppKit

@MainActor
final class MainMenuKeeper {
    private let build: () -> NSMenu
    private var installed: NSMenu?
    private var observation: NSKeyValueObservation?

    init(build: @escaping () -> NSMenu) {
        self.build = build
    }

    func install() {
        let menu = build()
        installed = menu
        NSApp.mainMenu = menu
        guard observation == nil else { return }
        observation = NSApp.observe(\.mainMenu) { [weak self] _, _ in
            Task { @MainActor [weak self] in
                guard let self else { return }
                restoreIfReplaced()
            }
        }
    }

    func stop() {
        observation?.invalidate()
        observation = nil
    }

    private func restoreIfReplaced() {
        guard observation != nil, NSApp.mainMenu !== installed else { return }
        install()
    }
}
