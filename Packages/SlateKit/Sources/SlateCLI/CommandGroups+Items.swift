import ArgumentParser

extension CommandGroups {
    static var items: [any ParsableCommand.Type] {
        [NoteCommand.self, FileCommand.self, TrashCommand.self]
    }
}
