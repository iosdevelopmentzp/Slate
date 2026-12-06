import Foundation
import SlateDomain

extension EditorStore {
    var isHeaderFolded: Bool {
        calm.isFolded
    }

    var isPageQuiet: Bool {
        calm.isQuiet
    }

    func calmTyped() {
        calm.typed(at: clock.now())
    }

    func calmWake() {
        calm.wake()
    }

    func scrollEdgeChanged(_ isPast: Bool) {
        calm.fold(isPast)
    }
}
