import ArgumentParser

struct FolderCommand: AsyncParsableCommand {
    static let configuration = CommandConfiguration(
        commandName: "folder",
        abstract: "List, make, rename, move, delete, colour and order folders.",
        subcommands: [
            FolderListCommand.self, FolderNewCommand.self, FolderRenameCommand.self, FolderMoveCommand.self,
            FolderDeleteCommand.self, FolderColorCommand.self, FolderIconCommand.self, FolderOrderCommand.self,
        ]
    )
}
