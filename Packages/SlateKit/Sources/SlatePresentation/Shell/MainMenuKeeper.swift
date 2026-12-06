import AppKit

@MainActor
final class MainMenuKeeper {
    private let build: () -> NSMenu
    private var installed: NSMenu?
    private var builtItems: [NSMenuItem] = []
    private var observation: NSKeyValueObservation?

    init(build: @escaping () -> NSMenu) {
        self.build = build
    }

    func install() {
        if isIntact == false {
            rebuild()
        }
        guard observation == nil else { return }
        observation = NSApplication.shared.observe(\.mainMenu) { [weak self] _, _ in
            Task { @MainActor [weak self] in
                guard let self else { return }
                restoreIfReplaced()
            }
        }
    }

    func rebuild() {
        let menu = build()
        installed = menu
        builtItems = menu.items
        NSApplication.shared.mainMenu = menu
        if let window = menu.item(withTitle: "Window")?.submenu {
            NSApplication.shared.windowsMenu = window
        }
    }

    func stop() {
        observation?.invalidate()
        observation = nil
    }

    private var isIntact: Bool {
        guard let installed, NSApplication.shared.mainMenu === installed else { return false }
        return installed.items.count == builtItems.count && zip(installed.items, builtItems).allSatisfy { $0 === $1 }
    }

    private func restoreIfReplaced() {
        guard observation != nil, isIntact == false else { return }
        rebuild()
    }
}
