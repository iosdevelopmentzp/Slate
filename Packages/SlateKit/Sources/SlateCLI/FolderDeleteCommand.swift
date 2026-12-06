import ArgumentParser
import Foundation
import SlateDomain

struct FolderDeleteCommand: VaultCommand {
    static let configuration = CommandConfiguration(
        commandName: "delete",
        abstract: "Delete a folder. Its notes move to the parent folder, or to the default folder for a top-level folder. Other files go to the macOS Trash."
    )

    @Argument(help: "The folder to delete.") var folder: String
    @OptionGroup var edit: EditOptions
    @OptionGroup var options: VaultOptions

    func run(_ container: CLIContainer) async throws {
        let path = try container.lookup.folder(folder)
        try await container.apply(VaultEditPlan(.folderDelete(path)), edit: edit, json: options.json)
    }
}
