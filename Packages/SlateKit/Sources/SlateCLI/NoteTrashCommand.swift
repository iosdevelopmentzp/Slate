import ArgumentParser
import Foundation
import SlateDomain

struct NoteTrashCommand: VaultCommand {
    static let configuration = CommandConfiguration(commandName: "trash", abstract: "Move a note to the Slate Trash. It stays there for 30 days; slate note restore brings it back.")

    @Argument(help: "The note: its id, path, slate:// link or exact title.") var note: String
    @OptionGroup var edit: EditOptions
    @OptionGroup var options: VaultOptions

    func run(_ container: CLIContainer) async throws {
        let path = try await container.note(note)
        try await container.apply(VaultEditPlan(.noteTrash(path)), edit: edit, json: options.json)
    }
}
