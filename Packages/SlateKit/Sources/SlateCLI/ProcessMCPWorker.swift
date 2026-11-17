import Foundation

struct ProcessMCPWorker: MCPWorker {
    let lines: AsyncStream<String>
    private let process: Process
    private let input: FileHandle

    init(executable: URL, arguments: [String]) throws {
        let process = Process()
        let input = Pipe()
        let output = Pipe()
        process.executableURL = executable
        process.arguments = arguments
        process.standardInput = input
        process.standardOutput = output
        process.standardError = FileHandle.standardError
        try process.run()
        lines = LineReader.lines(of: output.fileHandleForReading)
        self.process = process
        self.input = input.fileHandleForWriting
    }

    func send(_ line: String) {
        try? input.write(contentsOf: Data((line + "\n").utf8))
    }

    func stop() async {
        try? input.close()
        for _ in 0..<40 where process.isRunning {
            try? await Task.sleep(for: .milliseconds(50))
        }
        if process.isRunning {
            process.terminate()
        }
    }
}
