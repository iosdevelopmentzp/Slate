import Foundation

package struct SearchFieldCommands {
    package var onMove: (Int) -> Void
    package var onSubmit: () -> Void
    package var onCancel: () -> Void

    package init(onMove: @escaping (Int) -> Void = { _ in }, onSubmit: @escaping () -> Void = {}, onCancel: @escaping () -> Void = {}) {
        self.onMove = onMove
        self.onSubmit = onSubmit
        self.onCancel = onCancel
    }
}
