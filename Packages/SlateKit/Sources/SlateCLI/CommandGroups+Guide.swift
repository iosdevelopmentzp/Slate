import ArgumentParser

extension CommandGroups {
    static var guide: [any ParsableCommand.Type] {
        [DocsCommand.self]
    }
}
