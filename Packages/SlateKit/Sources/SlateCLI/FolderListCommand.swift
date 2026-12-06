import ArgumentParser
import Foundation
import SlateDomain

struct FolderListCommand: VaultCommand {
    static let configuration = CommandConfiguration(commandName: "list", abstract: "List every folder with its colour, icon, place and number of notes.")

    @OptionGroup var options: VaultOptions

    func run(_ container: CLIContainer) async throws {
        let objects = FolderListing.objects(try await container.useCases.readTree.execute())
        if options.json {
            print(EditOutput.json(objects))
        } else {
            objects.map(FolderListing.line).forEach { print($0) }
        }
    }
}
