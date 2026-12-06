import ArgumentParser
import Foundation
import SlateDomain

struct NoteMoveCommand: VaultCommand {
    static let configuration = CommandConfiguration(commandName: "move", abstract: "Move a note to another folder. Links to its images keep working.")

    @Argument(help: "The note: its id, path, slate:// link or exact title.") var note: String
    @Option(help: "The folder to move it to.") var to: String
    @OptionGroup var edit: EditOptions
    @OptionGroup var options: VaultOptions

    func run(_ container: CLIContainer) async throws {
        let path = try await container.note(note)
        let folder = try container.lookup.folder(to)
        try await container.apply(VaultEditPlan(.noteMove(path, to: folder)), edit: edit, json: options.json)
    }
}
