import Foundation

enum SaveIndicatorMapper {
    static let slowSave: Duration = .seconds(1)

    static func isSaving(_ state: SaveState) -> Bool {
        state == .saving
    }

    static func text(for state: SaveState, isSlow: Bool) -> String? {
        guard isSaving(state), isSlow else { return nil }
        return "Saving…"
    }
}
