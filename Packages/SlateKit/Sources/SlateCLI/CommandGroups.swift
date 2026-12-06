import ArgumentParser

enum CommandGroups {
    static var all: [any ParsableCommand.Type] {
        notes + folders + items + plans + guide + system
    }
}
