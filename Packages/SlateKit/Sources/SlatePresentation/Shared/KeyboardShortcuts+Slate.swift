import AppKit
import KeyboardShortcuts

extension KeyboardShortcuts.Name {
    static let togglePanel = Self("togglePanel")
    static let capture = Self("capture")
    static let newNote = Self("newNote")

    static func setInstalledDefaults() {
        _ = Self(togglePanel.rawValue, default: .init(.n, modifiers: [.option, .command]))
        _ = Self(capture.rawValue, default: .init(.space, modifiers: [.control, .option]))
    }
}
