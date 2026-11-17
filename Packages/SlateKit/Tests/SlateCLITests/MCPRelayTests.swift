import Foundation
import SlateTestSupport
import Testing
@testable import SlateCLI

@Suite struct MCPRelayTests {
    private let folder: TemporaryDirectory
    private let tool: URL
    private let input: AsyncThrowingStream<String, any Error>
    private let client: AsyncThrowingStream<String, any Error>.Continuation
    private let output = LineSink()
    private let workers = WorkerList()

    init() throws {
        folder = try TemporaryDirectory()
        tool = folder.url.appendingPathComponent("slate")
        try Data("old".utf8).write(to: tool)
        (input, client) = AsyncThrowingStream<String, any Error>.makeStream()
    }

    private static let initialize = #"{"jsonrpc":"2.0","id":0,"method":"initialize","params":{}}"#
    private static let initialized = #"{"jsonrpc":"2.0","method":"notifications/initialized"}"#

    private static func call(_ id: Int) -> String {
        #"{"jsonrpc":"2.0","id":\#(id),"method":"tools/call","params":{"name":"list_folders"}}"#
    }

    private func start(holdsAnswers: Bool = false) -> Task<Void, any Error> {
        let relay = MCPRelay(executable: ExecutableStamp(path: tool.path)) { [workers] in
            workers.make(holdsAnswers: holdsAnswers)
        } output: { [output] line in
            output.append(line)
        }
        return Task { try await relay.run(input) }
    }

    private func handshake() async throws {
        client.yield(Self.initialize)
        client.yield(Self.initialized)
        try await waitUntil { output.lines.count == 1 }
    }

    private func replaceTool() throws {
        let new = folder.url.appendingPathComponent("slate.new")
        try Data("new".utf8).write(to: new)
        _ = try FileManager.default.replaceItemAt(tool, withItemAt: new)
    }

    @Test func passesLinesBothWays() async throws {
        let task = start()
        try await handshake()
        client.yield(Self.call(1))
        try await waitUntil { output.lines.count == 2 }

        #expect(output.lines[1].contains(#""worker":"1""#))
        #expect(workers.all.count == 1)
        client.finish()
        try await task.value
    }

    @Test func startsTheNewVersionAfterAnInstallAndRepeatsTheHandshake() async throws {
        let task = start()
        try await handshake()
        try replaceTool()
        client.yield(Self.call(1))
        try await waitUntil { output.lines.count == 3 }

        let first = try #require(workers.all.first)
        let second = try #require(workers.all.last)
        #expect(workers.all.count == 2)
        #expect(first.stopped)
        #expect(second.sent == [Self.initialize, Self.initialized, Self.call(1)])
        #expect(output.lines[1] == MCPRelay.toolsChanged)
        #expect(output.lines[2].contains(#""worker":"2""#))
        #expect(output.lines.filter { $0.contains(#""id":0"#) }.count == 1)

        client.yield(Self.call(2))
        try await waitUntil { output.lines.count == 4 }
        #expect(workers.all.count == 2)
        client.finish()
        try await task.value
    }

    @Test func waitsForOpenCallsBeforeItRestarts() async throws {
        let task = start(holdsAnswers: true)
        try await handshake()
        client.yield(Self.call(1))
        let first = try #require(workers.all.first)
        try await waitUntil { first.held == ["1"] }
        try replaceTool()
        client.yield(Self.call(2))
        first.answer("1")
        try await waitUntil { workers.all.count == 2 }
        let second = try #require(workers.all.last)
        try await waitUntil { second.held == ["2"] }

        #expect(first.sent == [Self.initialize, Self.initialized, Self.call(1)])
        #expect(output.lines[1].contains(#""worker":"1""#))
        #expect(output.lines[2] == MCPRelay.toolsChanged)
        client.finish()
        try await task.value
    }

    @Test func answersOpenCallsWithAnErrorWhenTheWorkerStopsAndStartsAgainOnTheNextCall() async throws {
        let task = start(holdsAnswers: true)
        try await handshake()
        client.yield(Self.call(1))
        let first = try #require(workers.all.first)
        try await waitUntil { first.held == ["1"] }
        first.crash()
        try await waitUntil { output.lines.count == 2 }

        #expect(output.lines[1] == JSONRPCLine.error(id: "1", message: MCPRelay.workerGone))
        client.yield(Self.call(2))
        try await waitUntil { workers.all.count == 2 }
        let second = try #require(workers.all.last)
        try await waitUntil { second.held == ["2"] }
        #expect(second.sent == [Self.initialize, Self.initialized, Self.call(2)])
        client.finish()
        try await task.value
    }
}

private final class LineSink: @unchecked Sendable {
    private let lock = NSLock()
    private var stored: [String] = []

    var lines: [String] { lock.withLock { stored } }

    func append(_ line: String) {
        lock.withLock { stored.append(line) }
    }
}

private final class WorkerList: @unchecked Sendable {
    private let lock = NSLock()
    private var stored: [FakeMCPWorker] = []

    var all: [FakeMCPWorker] { lock.withLock { stored } }

    func make(holdsAnswers: Bool) -> FakeMCPWorker {
        lock.withLock {
            let worker = FakeMCPWorker(name: "\(stored.count + 1)", holdsAnswers: holdsAnswers)
            stored.append(worker)
            return worker
        }
    }
}
