import ArgumentParser
import Foundation
import SlateDomain

struct FolderOrderCommand: VaultCommand {
    static let configuration = CommandConfiguration(commandName: "order", abstract: "Set the place of a top-level folder in the sidebar, among folders or among projects.")

    @Argument(help: "The top-level folder.") var folder: String
    @Option(help: "Put it before this folder.") var before: String?
    @Option(help: "Put it after this folder.") var after: String?
    @Flag(help: "Put it first.") var first = false
    @Flag(help: "Put it last.") var last = false
    @OptionGroup var edit: EditOptions
    @OptionGroup var options: VaultOptions

    func validate() throws {
        let given = [before != nil, after != nil, first, last].filter { $0 }.count
        guard given == 1 else { throw ValidationError("Pass one of --before <folder>, --after <folder>, --first or --last.") }
    }

    func run(_ container: CLIContainer) async throws {
        let path = try container.lookup.folder(folder)
        try await container.apply(VaultEditPlan(.folderOrder(path, place: try place(container.lookup))), edit: edit, json: options.json)
    }

    private func place(_ lookup: VaultLookup) throws -> SpacePlace {
        if let before { return .before(SpaceName(rawValue: try lookup.folder(before).rawValue)) }
        if let after { return .after(SpaceName(rawValue: try lookup.folder(after).rawValue)) }
        return first ? .first : .last
    }
}
