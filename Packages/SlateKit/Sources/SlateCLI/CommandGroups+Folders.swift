import ArgumentParser

extension CommandGroups {
    static var folders: [any ParsableCommand.Type] {
        [FolderCommand.self]
    }
}
