import Foundation

protocol MCPWorker: Sendable {
    var lines: AsyncStream<String> { get }
    func send(_ line: String)
    func stop() async
}
