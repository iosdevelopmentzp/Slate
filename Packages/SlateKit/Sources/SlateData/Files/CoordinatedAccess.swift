import Foundation
import SlateDomain

final class CoordinatedAccess: @unchecked Sendable {
    private enum State {
        case waiting
        case granted
        case abandoned
    }

    private let lock = NSLock()
    private let granted = DispatchSemaphore(value: 0)
    private let released = DispatchSemaphore(value: 0)
    private var state = State.waiting
    private var succeeded = false
    private(set) var error: (any Error)?

    func grant(error: (any Error)?) -> Bool {
        let accepted = lock.withLock {
            guard state == .waiting else { return false }
            state = .granted
            self.error = error
            return true
        }
        guard accepted else { return false }
        granted.signal()
        guard error == nil else { return false }
        released.wait()
        return lock.withLock { succeeded }
    }

    func waitForGrant(_ timeout: DispatchTimeInterval) -> Bool {
        if granted.wait(timeout: .now() + timeout) == .success { return true }
        return lock.withLock {
            guard state == .waiting else { return true }
            state = .abandoned
            return false
        }
    }

    func release(succeeded: Bool) {
        lock.withLock { self.succeeded = succeeded }
        released.signal()
    }
}
