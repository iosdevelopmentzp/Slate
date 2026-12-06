import AppKit
import Observation

@MainActor
@Observable
package final class BlockPress {
    package private(set) var isMouseDown = false

    @ObservationIgnored private var monitor: Any?

    package init(listens: Bool = true) {
        guard listens else { return }
        monitor = NSEvent.addLocalMonitorForEvents(matching: [.leftMouseDown, .leftMouseUp, .leftMouseDragged, .mouseMoved]) { [weak self] event in
            self?.handle(event.type)
            return event
        }
    }

    package func handle(_ type: NSEvent.EventType) {
        let isDown = type == .leftMouseDown
        if isMouseDown != isDown { isMouseDown = isDown }
    }

    package func isPressing(hasAction: Bool, isHovered: Bool) -> Bool {
        hasAction && isHovered && isMouseDown
    }
}
