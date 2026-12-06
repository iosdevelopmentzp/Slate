import ArgumentParser

struct FileCommand: AsyncParsableCommand {
    static let configuration = CommandConfiguration(
        commandName: "file",
        abstract: "Move, rename and trash files that are not notes, like images, PDFs and logs.",
        subcommands: [FileMoveCommand.self, FileRenameCommand.self, FileTrashCommand.self]
    )
}
