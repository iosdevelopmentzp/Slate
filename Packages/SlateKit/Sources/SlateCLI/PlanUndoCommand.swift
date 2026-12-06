import ArgumentParser
import Foundation
import SlateDomain

struct PlanUndoCommand: VaultCommand {
    static let configuration = CommandConfiguration(commandName: "undo", abstract: "Put back the last applied plan, or the plan with the id. A step whose item moved since is skipped.")

    @Argument(help: "The id of the plan, from the answer of apply. Default: the last one.") var id: String?
    @OptionGroup var edit: EditOptions
    @OptionGroup var options: VaultOptions

    func run(_ container: CLIContainer) async throws {
        try await container.refreshIndex()
        try container.show(try await container.useCases.undoPlan.execute(id, dryRun: edit.dryRun), json: options.json)
    }
}
