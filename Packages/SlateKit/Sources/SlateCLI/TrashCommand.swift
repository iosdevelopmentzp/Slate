import ArgumentParser

struct TrashCommand: AsyncParsableCommand {
    static let configuration = CommandConfiguration(
        commandName: "trash",
        abstract: "The notes in the Slate Trash.",
        subcommands: [TrashListCommand.self]
    )
}
