import Foundation

enum ShellColumn: CaseIterable, Equatable {
    case sidebar
    case list
    case title
    case text

    var holdsRows: Bool {
        self == .sidebar || self == .list
    }

    static func visible(showsSidebar: Bool, showsList: Bool, hasPage: Bool) -> [ShellColumn] {
        allCases.filter { column in
            switch column {
            case .sidebar: showsSidebar
            case .list: showsList
            case .title, .text: hasPage
            }
        }
    }

    static func next(after current: ShellColumn?, forward: Bool, in visible: [ShellColumn]) -> ShellColumn? {
        guard let current, let position = allCases.firstIndex(of: current) else {
            return forward ? visible.first : visible.last
        }
        let candidates = forward ? Array(allCases[(position + 1)...]) : allCases[..<position].reversed()
        return candidates.first { visible.contains($0) }
    }
}
