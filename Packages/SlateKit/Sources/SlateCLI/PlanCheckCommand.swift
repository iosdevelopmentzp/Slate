import ArgumentParser
import Foundation
import SlateDomain

struct PlanCheckCommand: VaultCommand {
    static let configuration = CommandConfiguration(commandName: "check", abstract: "Check a plan and print what each step would do. Changes nothing.")

    @Argument(help: "The plan file, or - for standard input.") var file: String
    @OptionGroup var options: VaultOptions

    func run(_ container: CLIContainer) async throws {
        let plan = try await PlanCommand.plan(from: file, container: container)
        try container.show(try await container.useCases.applyEdits.execute(plan, dryRun: true), json: options.json)
    }
}
