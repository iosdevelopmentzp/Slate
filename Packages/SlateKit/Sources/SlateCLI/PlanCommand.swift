import ArgumentParser
import Foundation
import SlateDomain

struct PlanCommand: AsyncParsableCommand {
    static let configuration = CommandConfiguration(
        commandName: "plan",
        abstract: "Check, apply and undo a plan: many changes to folders, notes and files in one JSON file.",
        subcommands: [PlanCheckCommand.self, PlanApplyCommand.self, PlanUndoCommand.self]
    )

    static func read(_ file: String) throws -> Data {
        guard file != "-" else { return FileHandle.standardInput.readDataToEndOfFile() }
        let url = URL(fileURLWithPath: (file as NSString).expandingTildeInPath)
        guard let data = try? Data(contentsOf: url) else { throw CLIError.nothingToDo("Cannot read the plan file \(file).") }
        return data
    }

    static func plan(from file: String, container: CLIContainer) async throws -> VaultEditPlan {
        let plan = try VaultEditPlanCodec.decode(try read(file))
        try await container.refreshIndex()
        return try await PlanReferences(lookup: container.lookup).resolved(plan)
    }
}
