import ArgumentParser
import Foundation
import SlateDomain

struct FileTrashCommand: VaultCommand {
    static let configuration = CommandConfiguration(commandName: "trash", abstract: "Move a file that is not a note to the macOS Trash. Put it back from the Trash in Finder.")

    @Argument(help: "The path of the file inside the notes folder, like Work/report.pdf.") var file: String
    @OptionGroup var edit: EditOptions
    @OptionGroup var options: VaultOptions

    func run(_ container: CLIContainer) async throws {
        let path = try container.file(file)
        try await container.apply(VaultEditPlan(.fileTrash(path)), edit: edit, json: options.json)
    }
}
