import Foundation

package enum VaultEditPlanner {
    typealias Step = VaultEditPreview.Step

    package static func preview(_ plan: VaultEditPlan, tree start: VaultTree) -> VaultEditPreview {
        var tree = start
        var steps: [Step] = []
        for edit in plan.steps {
            do {
                steps.append(try check(edit, in: &tree))
            } catch {
                steps.append(Step(edit: edit, refusal: error.localizedDescription, from: edit.subject))
            }
        }
        return VaultEditPreview(steps: steps, tree: tree)
    }

    private static func check(_ edit: VaultEdit, in tree: inout VaultTree) throws -> Step {
        var copy = tree
        let step: Step
        switch edit {
        case .folderNew(let folder):
            step = try newFolder(folder, in: &copy)
        case .folderRename(let folder, let name):
            step = try renameFolder(folder, to: name, in: &copy)
        case .folderMove(let folder, let parent):
            step = try moveFolder(folder, into: parent, in: &copy)
        case .folderDelete(let folder):
            step = try deleteFolder(folder, in: &copy)
        case .folderLook(let folder, let color, let icon):
            step = try look(folder, color: color, icon: icon, in: &copy)
        case .folderOrder(let folder, let place):
            step = try order(folder, place: place, in: &copy)
        case .noteMove(let path, let folder):
            step = try moveNote(path, to: folder, in: &copy)
        case .noteRename(let path, let title):
            step = try renameNote(path, title: title, in: &copy)
        case .noteTrash(let path):
            step = try trashNote(path, in: &copy)
        case .noteRestore(let path):
            step = try restoreNote(path, in: &copy)
        case .notePin(let path, let pinned):
            step = try pinNote(path, pinned: pinned, in: copy)
        case .fileMove(let path, let folder):
            step = try moveFile(path, to: folder, in: &copy)
        case .fileRename(let path, let name):
            step = try renameFile(path, to: name, in: &copy)
        case .fileTrash(let path):
            step = try trashFile(path, in: &copy)
        }
        tree = copy
        return step
    }

    static func existing(_ folder: FolderPath, in tree: VaultTree) throws -> FolderPath {
        guard let found = tree.folder(matching: folder) else { throw VaultEditError.noFolder(folder.rawValue) }
        return found
    }

    static func existingSpace(_ folder: FolderPath, in tree: VaultTree) throws -> Space {
        let found = try existing(folder, in: tree)
        guard let space = tree.space(found) else { throw VaultEditError.subFolderLook(found.rawValue) }
        return space
    }

    static func folderName(_ name: String) throws -> String {
        guard AgentPathPolicy.isProtected([name.trimmingCharacters(in: .whitespacesAndNewlines)]) == false,
              let valid = SpaceNamePolicy.validated(name)
        else { throw VaultError.invalidName(name) }
        return valid.rawValue
    }

    static func place(_ parent: FolderPath?) -> String {
        parent?.rawValue ?? "The top level"
    }

    static func ensureFolders(_ folder: FolderPath, in tree: inout VaultTree) throws -> FolderPath {
        var resolved: FolderPath?
        for component in folder.components {
            let wanted = resolved?.appending(component) ?? FolderPath(rawValue: component)
            if let found = tree.folder(matching: wanted) {
                resolved = found
                continue
            }
            let name = try folderName(component)
            let created = resolved?.appending(name) ?? FolderPath(rawValue: name)
            if created.isSpace {
                tree.spaces.spaces.append(Space(folder: created.space, icon: SpaceIcon.folder.symbol, defaultType: NoteType.defaultName))
            } else {
                tree.subfolders.append(created)
            }
            resolved = created
        }
        guard let resolved else { throw AgentError.badFolder(folder.rawValue) }
        return resolved
    }
}
