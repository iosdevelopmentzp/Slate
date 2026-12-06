import ArgumentParser
import Foundation
import SlateDomain

struct NoteRenameCommand: VaultCommand {
    static let configuration = CommandConfiguration(commandName: "rename", abstract: "Change the title of a note. The file name and the [[links]] in other notes follow.")

    @Argument(help: "The note: its id, path, slate:// link or exact title.") var note: String
    @Argument(help: "The new title.") var title: String
    @OptionGroup var edit: EditOptions
    @OptionGroup var options: VaultOptions

    func run(_ container: CLIContainer) async throws {
        let path = try await container.note(note)
        try await container.apply(VaultEditPlan(.noteRename(path, title: title)), edit: edit, json: options.json)
    }
}
