import ArgumentParser
import Foundation
import SlateDomain

struct FileMoveCommand: VaultCommand {
    static let configuration = CommandConfiguration(commandName: "move", abstract: "Move a file that is not a note to another folder.")

    @Argument(help: "The path of the file inside the notes folder, like Work/report.pdf.") var file: String
    @Option(help: "The folder to move it to.") var to: String
    @OptionGroup var edit: EditOptions
    @OptionGroup var options: VaultOptions

    func run(_ container: CLIContainer) async throws {
        let path = try container.file(file)
        let folder = try container.lookup.folder(to)
        try await container.apply(VaultEditPlan(.fileMove(path, to: folder)), edit: edit, json: options.json)
    }
}
