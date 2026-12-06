import ArgumentParser
import Foundation
import SlateDomain

struct FolderNewCommand: VaultCommand {
    static let configuration = CommandConfiguration(commandName: "new", abstract: "Make a folder. A missing parent folder is made too.")

    @Argument(help: "The path of the new folder, like Work/Archive.") var path: String
    @OptionGroup var edit: EditOptions
    @OptionGroup var options: VaultOptions

    func run(_ container: CLIContainer) async throws {
        let folder = try container.lookup.folder(path)
        try await container.apply(VaultEditPlan(.folderNew(folder)), edit: edit, json: options.json)
    }
}
