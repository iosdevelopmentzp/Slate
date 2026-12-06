import Foundation

enum SidebarHeader: Hashable {
    case folders
    case projects

    static func of(_ editing: FolderEdit?) -> SidebarHeader? {
        switch editing {
        case .new: .folders
        case .newProject: .projects
        default: nil
        }
    }
}
