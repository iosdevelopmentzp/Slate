import ArgumentParser
import Foundation
import SlateDomain

struct FolderRenameCommand: VaultCommand {
    static let configuration = CommandConfiguration(commandName: "rename", abstract: "Rename a top-level folder or a sub-folder.")

    @Argument(help: "The folder, like Work/Clients.") var folder: String
    @Argument(help: "The new name, without the path.") var name: String
    @OptionGroup var edit: EditOptions
    @OptionGroup var options: VaultOptions

    func run(_ container: CLIContainer) async throws {
        let path = try container.lookup.folder(folder)
        try await container.apply(VaultEditPlan(.folderRename(path, name: name)), edit: edit, json: options.json)
    }
}
