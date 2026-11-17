import Foundation

actor MCPRelay {
    static let toolsChanged = "{\"jsonrpc\":\"2.0\",\"method\":\"notifications/tools/list_changed\"}"
    static let workerGone = "The Slate server stopped. Nothing was changed. Call the tool again."

    private let launch: @Sendable () throws -> any MCPWorker
    private let output: @Sendable (String) -> Void
    private var executable: ExecutableStamp?
    private var worker: (any MCPWorker)?
    private var generation = 0
    private var stopping = false
    private var initialize: JSONRPCLine?
    private var initialized: JSONRPCLine?
    private var inFlight: Set<String> = []
    private var drained: [CheckedContinuation<Void, Never>] = []
    private var handshake: (id: String, continuation: CheckedContinuation<Void, Never>)?

    init(executable: ExecutableStamp?, launch: @escaping @Sendable () throws -> any MCPWorker, output: @escaping @Sendable (String) -> Void) {
        self.executable = executable
        self.launch = launch
        self.output = output
    }

    func run<Input: AsyncSequence>(_ input: Input) async throws where Input.Element == String {
        start()
        for try await text in input {
            await forward(JSONRPCLine(text))
        }
        await stopWorker()
    }

    private func forward(_ line: JSONRPCLine) async {
        if line.method == "initialize" {
            initialize = line
        }
        if line.method == "notifications/initialized" {
            initialized = line
        }
        if line.isRequest, initialized != nil, worker == nil || executable?.isReplaced == true {
            await restart()
        }
        guard let worker else {
            if let id = line.id, line.isRequest {
                output(JSONRPCLine.error(id: id, message: Self.workerGone))
            }
            return
        }
        if let id = line.id, line.isRequest {
            inFlight.insert(id)
        }
        worker.send(line.text)
    }

    private func start() {
        guard let started = try? launch() else { return }
        generation += 1
        let current = generation
        worker = started
        Task {
            for await text in started.lines {
                received(JSONRPCLine(text), from: current)
            }
            ended(current)
        }
    }

    private func restart() async {
        if inFlight.isEmpty == false {
            await withCheckedContinuation { drained.append($0) }
        }
        await stopWorker()
        executable = executable.flatMap { ExecutableStamp(path: $0.path) }
        start()
        guard let worker, let initialize, let id = initialize.id else { return }
        await withCheckedContinuation { continuation in
            handshake = (id, continuation)
            worker.send(initialize.text)
        }
        if let initialized {
            worker.send(initialized.text)
        }
        output(Self.toolsChanged)
    }

    private func stopWorker() async {
        guard let worker else { return }
        stopping = true
        await worker.stop()
        self.worker = nil
        stopping = false
    }

    private func received(_ line: JSONRPCLine, from source: Int) {
        guard source == generation else { return }
        if let pending = handshake, line.isResponse, line.id == pending.id {
            handshake = nil
            pending.continuation.resume()
            return
        }
        if let id = line.id, line.isResponse {
            finish(id)
        }
        output(line.text)
    }

    private func ended(_ source: Int) {
        guard source == generation, stopping == false else { return }
        worker = nil
        handshake?.continuation.resume()
        handshake = nil
        for id in inFlight {
            output(JSONRPCLine.error(id: id, message: Self.workerGone))
        }
        inFlight.removeAll()
        resumeDrained()
    }

    private func finish(_ id: String) {
        inFlight.remove(id)
        if inFlight.isEmpty {
            resumeDrained()
        }
    }

    private func resumeDrained() {
        let waiting = drained
        drained.removeAll()
        waiting.forEach { $0.resume() }
    }
}
