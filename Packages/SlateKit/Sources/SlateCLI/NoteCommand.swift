import ArgumentParser

struct NoteCommand: AsyncParsableCommand {
    static let configuration = CommandConfiguration(
        commandName: "note",
        abstract: "Move, rename, trash, restore and pin notes. A note is its id, its path, its slate:// link or its exact title.",
        subcommands: [NoteMoveCommand.self, NoteRenameCommand.self, NoteTrashCommand.self, NoteRestoreCommand.self, NotePinCommand.self]
    )
}
