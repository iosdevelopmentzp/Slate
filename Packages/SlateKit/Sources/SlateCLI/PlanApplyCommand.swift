import ArgumentParser
import Foundation
import SlateDomain

struct PlanApplyCommand: VaultCommand {
    static let configuration = CommandConfiguration(commandName: "apply", abstract: "Run a plan. Slate checks every step first; when one is refused, nothing runs.")

    @Argument(help: "The plan file, or - for standard input.") var file: String
    @OptionGroup var edit: EditOptions
    @OptionGroup var options: VaultOptions

    func run(_ container: CLIContainer) async throws {
        let plan = try await PlanCommand.plan(from: file, container: container)
        try container.show(try await container.useCases.applyEdits.execute(plan, dryRun: edit.dryRun), json: options.json)
    }
}
