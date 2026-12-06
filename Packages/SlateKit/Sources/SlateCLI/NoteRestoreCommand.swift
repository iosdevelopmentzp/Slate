import ArgumentParser
import Foundation
import SlateDomain

struct NoteRestoreCommand: VaultCommand {
    static let configuration = CommandConfiguration(commandName: "restore", abstract: "Bring a note back from the Slate Trash to the folder it came from. When several trashed notes had the path, the newest one comes back.")

    @Argument(help: "The path the note had, from slate trash list, like Notes/Groceries.md.") var path: String
    @OptionGroup var edit: EditOptions
    @OptionGroup var options: VaultOptions

    func run(_ container: CLIContainer) async throws {
        let original = try container.trashedNote(path)
        try await container.apply(VaultEditPlan(.noteRestore(original)), edit: edit, json: options.json)
    }
}
