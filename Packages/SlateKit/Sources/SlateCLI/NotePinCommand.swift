import ArgumentParser
import Foundation
import SlateDomain

struct NotePinCommand: VaultCommand {
    static let configuration = CommandConfiguration(commandName: "pin", abstract: "Pin a note to the top of its list, or unpin it with --off.")

    @Argument(help: "The note: its id, path, slate:// link or exact title.") var note: String
    @Flag(help: "Unpin the note.") var off = false
    @OptionGroup var edit: EditOptions
    @OptionGroup var options: VaultOptions

    func run(_ container: CLIContainer) async throws {
        let path = try await container.note(note)
        try await container.apply(VaultEditPlan(.notePin(path, pinned: off == false)), edit: edit, json: options.json)
    }
}
