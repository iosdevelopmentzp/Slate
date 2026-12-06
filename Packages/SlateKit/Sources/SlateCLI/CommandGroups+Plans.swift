import ArgumentParser

extension CommandGroups {
    static var plans: [any ParsableCommand.Type] {
        [PlanCommand.self]
    }
}
