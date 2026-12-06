import ArgumentParser
import Foundation
import SlateDomain

struct TrashListCommand: VaultCommand {
    static let configuration = CommandConfiguration(commandName: "list", abstract: "List the notes in the Slate Trash, newest first: the path they had, the title and when they were moved there.")

    @OptionGroup var options: VaultOptions

    func run(_ container: CLIContainer) async throws {
        let objects = TrashListing.objects(try await container.ports.trash.items())
        if options.json {
            print(EditOutput.json(objects))
        } else {
            objects.map(TrashListing.line).forEach { print($0) }
        }
    }
}
