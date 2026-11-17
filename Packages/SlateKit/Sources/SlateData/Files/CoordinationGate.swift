import Foundation
import SlateDomain

final class CoordinationGate: @unchecked Sendable {
    let wait: DispatchTimeInterval
    let pause: TimeInterval
    private let now: @Sendable () -> Date
    private let lock = NSLock()
    private var closedUntil: Date?

    init(wait: DispatchTimeInterval = .seconds(1), pause: TimeInterval = 60, now: @escaping @Sendable () -> Date = Date.init) {
        self.wait = wait
        self.pause = pause
        self.now = now
    }

    var isOpen: Bool {
        lock.withLock {
            guard let closedUntil else { return true }
            return closedUntil <= now()
        }
    }

    func close() {
        lock.withLock { closedUntil = now().addingTimeInterval(pause) }
    }
}
