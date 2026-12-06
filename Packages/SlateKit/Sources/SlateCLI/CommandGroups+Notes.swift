import ArgumentParser

extension CommandGroups {
    static var notes: [any ParsableCommand.Type] {
        [NewCommand.self, OpenCommand.self, AppendCommand.self, TodayCommand.self, SearchCommand.self, ListCommand.self, PathCommand.self, ProjectCommand.self, TaskCommand.self]
    }
}
