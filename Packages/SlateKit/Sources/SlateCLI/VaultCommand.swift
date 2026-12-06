import ArgumentParser
import Foundation

protocol VaultCommand: AsyncParsableCommand {
    var options: VaultOptions { get }

    func run(_ container: CLIContainer) async throws
}

extension VaultCommand {
    func run() async throws {
        try await run(try CLIContainer(options: options))
    }
}
