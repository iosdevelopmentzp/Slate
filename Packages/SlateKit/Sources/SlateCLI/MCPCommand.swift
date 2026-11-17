import ArgumentParser
import Foundation
import MCP
import SlateDomain

struct MCPCommand: AsyncParsableCommand {
    static let configuration = CommandConfiguration(commandName: "mcp", abstract: "Run the MCP server for AI agents over standard input and output.")

    @OptionGroup var options: VaultOptions

    @Flag(name: .long, help: .hidden)
    var worker = false

    func run() async throws {
        if worker {
            try await serve()
        } else {
            try await relay()
        }
    }

    private func serve() async throws {
        let container = try CLIContainer(options: options)
        var runner = MCPToolRunner(root: container.root, ports: container.ports, useCases: container.useCases) { url in
            _ = try await CLIShell.open(url)
        }
        runner.executable = .current()
        let match = try? await container.useCases.findProject.execute(directory: runner.workingDirectory)
        let server = await MCPServerFactory.server(runner: runner, instructions: MCPServerFactory.instructions(for: match, root: container.root))
        try await server.start(transport: StdioTransport())
        await server.waitUntilCompleted()
    }

    private func relay() async throws {
        guard let executable = ExecutableStamp.current() else {
            try await serve()
            return
        }
        signal(SIGPIPE, SIG_IGN)
        let arguments = Array(CommandLine.arguments.dropFirst()) + ["--worker"]
        let relay = MCPRelay(executable: executable) {
            try ProcessMCPWorker(executable: URL(fileURLWithPath: executable.path), arguments: arguments)
        } output: { line in
            try? FileHandle.standardOutput.write(contentsOf: Data((line + "\n").utf8))
        }
        try await relay.run(LineReader.lines(of: .standardInput))
    }
}
