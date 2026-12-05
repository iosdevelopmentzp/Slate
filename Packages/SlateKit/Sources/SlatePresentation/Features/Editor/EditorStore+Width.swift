import Foundation
import SlateDomain

extension EditorStore {
    var isWide: Bool {
        wideNotes.isWide(document?.id)
    }

    func toggleWide() {
        wideNotes.toggle(document?.id)
    }
}
