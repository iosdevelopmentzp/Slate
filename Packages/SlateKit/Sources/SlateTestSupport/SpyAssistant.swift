import Foundation
import SlateDomain

package final class SpyAssistant: AssistantRunning, @unchecked Sendable {
    private let lock = NSLock()
    private var _messages: [String] = []
    private var _answer = "Answer"
    private var _error: AssistantError?
    private var _holds = false
    private var _waiting: [CheckedContinuation<Void, Never>] = []

    package init() {}

    package var messages: [String] {
        lock.withLock { _messages }
    }

    package var answer: String {
        get { lock.withLock { _answer } }
        set { lock.withLock { _answer = newValue } }
    }

    package var error: AssistantError? {
        get { lock.withLock { _error } }
        set { lock.withLock { _error = newValue } }
    }

    package var holds: Bool {
        get { lock.withLock { _holds } }
        set { lock.withLock { _holds = newValue } }
    }

    package func release() {
        let waiting = lock.withLock {
            _holds = false
            defer { _waiting.removeAll() }
            return _waiting
        }
        waiting.forEach { $0.resume() }
    }

    package func ask(_ message: String) async throws -> String {
        lock.withLock { _messages.append(message) }
        await withCheckedContinuation { continuation in
            let resumesNow = lock.withLock {
                guard _holds else { return true }
                _waiting.append(continuation)
                return false
            }
            if resumesNow {
                continuation.resume()
            }
        }
        try Task.checkCancellation()
        if let error {
            throw error
        }
        return answer
    }
}
