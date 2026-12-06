import ArgumentParser
import Foundation
import SlateDomain

struct FolderMoveCommand: VaultCommand {
    static let configuration = CommandConfiguration(commandName: "move", abstract: "Move a folder into another folder, or to the top level.")

    @Argument(help: "The folder to move.") var folder: String
    @Option(help: "The folder to move it into.") var into: String?
    @Flag(help: "Move it to the top level.") var top = false
    @OptionGroup var edit: EditOptions
    @OptionGroup var options: VaultOptions

    func validate() throws {
        guard (into == nil) != (top == false) else { throw ValidationError("Pass --into <folder> or --top.") }
    }

    func run(_ container: CLIContainer) async throws {
        let path = try container.lookup.folder(folder)
        let parent = try into.map(container.lookup.folder)
        try await container.apply(VaultEditPlan(.folderMove(path, into: parent)), edit: edit, json: options.json)
    }
}
