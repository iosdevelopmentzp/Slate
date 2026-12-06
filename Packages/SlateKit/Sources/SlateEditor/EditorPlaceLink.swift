import Foundation

@MainActor
package final class EditorPlaceLink {
    weak var controller: RichTextController?
    private var pending: (place: EditorPlace, markdown: String)?

    package init() {}

    package var place: EditorPlace? {
        controller?.place
    }

    package var pendingPlace: EditorPlace? {
        pending?.place
    }

    package func restore(_ place: EditorPlace, in markdown: String) {
        pending = (place, markdown)
        guard let controller, controller.markdown == markdown else { return }
        controller.takePlace(from: self)
    }

    package func cancel() {
        pending = nil
    }

    func take(for markdown: String) -> EditorPlace? {
        guard let pending else { return nil }
        self.pending = nil
        return pending.markdown == markdown ? pending.place : nil
    }
}
