import ArgumentParser

extension CommandGroups {
    static var system: [any ParsableCommand.Type] {
        [MCPCommand.self, VersionCommand.self]
    }
}
