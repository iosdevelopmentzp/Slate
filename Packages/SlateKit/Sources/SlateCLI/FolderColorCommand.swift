import ArgumentParser
import Foundation
import SlateDomain

struct FolderColorCommand: VaultCommand {
    static let configuration = CommandConfiguration(commandName: "color", abstract: "Set the colour of a top-level folder: red, orange, yellow, green, teal, blue, purple or pink.")

    @Argument(help: "The top-level folder.") var folder: String
    @Argument(help: "The colour.") var color: String
    @OptionGroup var edit: EditOptions
    @OptionGroup var options: VaultOptions

    func run(_ container: CLIContainer) async throws {
        let path = try container.lookup.folder(folder)
        let colour = try FolderLookArguments.color(color)
        try await container.apply(VaultEditPlan(.folderLook(path, color: colour, icon: nil)), edit: edit, json: options.json)
    }
}
