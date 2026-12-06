import ArgumentParser
import Foundation
import SlateDomain

struct FileRenameCommand: VaultCommand {
    static let configuration = CommandConfiguration(commandName: "rename", abstract: "Rename a file that is not a note. A name without an extension keeps the old extension.")

    @Argument(help: "The path of the file inside the notes folder, like Work/report.pdf.") var file: String
    @Argument(help: "The new name, without the path.") var name: String
    @OptionGroup var edit: EditOptions
    @OptionGroup var options: VaultOptions

    func run(_ container: CLIContainer) async throws {
        let path = try container.file(file)
        try await container.apply(VaultEditPlan(.fileRename(path, name: name)), edit: edit, json: options.json)
    }
}
