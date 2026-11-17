import Foundation
@testable import SlateCLI

final class FakeMCPWorker: MCPWorker, @unchecked Sendable {
    let name: String
    let lines: AsyncStream<String>
    private let continuation: AsyncStream<String>.Continuation
    private let lock = NSLock()
    private var sentLines: [String] = []
    private var heldIDs: [String] = []
    private var isStopped = false
    private let holdsAnswers: Bool

    init(name: String, holdsAnswers: Bool = false) {
        self.name = name
        self.holdsAnswers = holdsAnswers
        (lines, continuation) = AsyncStream<String>.makeStream()
    }

    var sent: [String] { lock.withLock { sentLines } }
    var stopped: Bool { lock.withLock { isStopped } }
    var held: [String] { lock.withLock { heldIDs } }

    func send(_ line: String) {
        let parsed = JSONRPCLine(line)
        lock.withLock { sentLines.append(line) }
        guard let id = parsed.id, parsed.isRequest else { return }
        if holdsAnswers, parsed.method != "initialize" {
            lock.withLock { heldIDs.append(id) }
            return
        }
        answer(id)
    }

    func answer(_ id: String) {
        continuation.yield("{\"jsonrpc\":\"2.0\",\"id\":\(id),\"result\":{\"worker\":\"\(name)\"}}")
    }

    func crash() {
        continuation.finish()
    }

    func stop() async {
        lock.withLock { isStopped = true }
        continuation.finish()
    }
}
