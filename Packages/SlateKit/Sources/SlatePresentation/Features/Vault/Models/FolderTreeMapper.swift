import Foundation
import SlateDomain

enum FolderTreeMapper {

    static func children(of parent: FolderPath, in folders: [FolderPath]) -> [FolderPath] {
        FolderTree(folders).children(of: parent)
    }

    static func nodes(below space: SpaceName, folders: [FolderPath], expanded: Set<FolderPath>) -> [FolderNode] {
        FolderTree(folders).nodes(below: space, expanded: expanded)
    }

    static func moveTargets(spaces: [SpaceName], folders: [FolderPath]) -> [FolderNode] {
        FolderTree(folders).moveTargets(spaces: spaces)
    }

    static func rows(for spaces: [Space], tree: FolderTree, expanded: Set<FolderPath>, defaultFolder: SpaceName) -> [FolderTreeRow] {
        spaces.flatMap { space -> [FolderTreeRow] in
            let root = FolderPath(space: space.folder)
            let isExpanded = expanded.contains(root)
            let disclosure = FolderRowMapper.disclosure(hasChildren: tree.hasChildren(root), isExpanded: isExpanded)
            let head = FolderRowMapper.row(for: space, defaultFolder: defaultFolder, disclosure: disclosure)
            guard isExpanded else { return [head] }
            return [head] + tree.nodes(below: space.folder, expanded: expanded).map { FolderRowMapper.row(for: $0, space: space) }
        }
    }

    static func dotFolder(open: FolderPath?, selected: FolderPath?, expanded: Set<FolderPath>) -> FolderPath? {
        guard let open else { return nil }
        var chain = [open]
        while let parent = chain.last?.parent {
            chain.append(parent)
        }
        var visible = chain.removeLast()
        for folder in chain.reversed() {
            guard expanded.contains(visible) else { break }
            visible = folder
        }
        return visible == selected ? nil : visible
    }

    static func fieldAnchor(for editing: FolderEdit?, in rows: [FolderTreeRow]) -> FolderPath? {
        let parent: FolderPath
        switch editing {
        case .newInside(let folder): parent = folder
        case .newTask(let project): parent = FolderPath(space: project)
        default: return nil
        }
        return rows.last { $0.id == parent || parent.contains($0.id) }?.id
    }
}
