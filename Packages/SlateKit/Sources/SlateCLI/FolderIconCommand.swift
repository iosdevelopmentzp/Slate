import ArgumentParser
import Foundation
import SlateDomain

struct FolderIconCommand: VaultCommand {
    static let configuration = CommandConfiguration(commandName: "icon", abstract: "Set the icon of a top-level folder, by its name (Star) or its symbol (star.fill).")

    @Argument(help: "The top-level folder.") var folder: String
    @Argument(help: "The icon.") var icon: String
    @OptionGroup var edit: EditOptions
    @OptionGroup var options: VaultOptions

    func run(_ container: CLIContainer) async throws {
        let path = try container.lookup.folder(folder)
        let symbol = try FolderLookArguments.icon(icon)
        try await container.apply(VaultEditPlan(.folderLook(path, color: nil, icon: symbol)), edit: edit, json: options.json)
    }
}
