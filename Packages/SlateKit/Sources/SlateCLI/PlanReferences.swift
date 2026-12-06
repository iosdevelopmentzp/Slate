import Foundation
import SlateDomain

struct PlanReferences: Sendable {
    let lookup: VaultLookup

    func resolved(_ plan: VaultEditPlan) async throws -> VaultEditPlan {
        var steps: [VaultEdit] = []
        for (offset, edit) in plan.steps.enumerated() {
            do {
                steps.append(try await resolved(edit))
            } catch {
                throw PlanError.badValue(offset + 1, edit.kind, error.localizedDescription)
            }
        }
        return VaultEditPlan(steps: steps)
    }

    private func resolved(_ edit: VaultEdit) async throws -> VaultEdit {
        switch edit {
        case .folderNew(let path): .folderNew(try folder(path))
        case .folderRename(let path, let name): .folderRename(try folder(path), name: name)
        case .folderMove(let path, let into): .folderMove(try folder(path), into: try into.map(folder))
        case .folderDelete(let path): .folderDelete(try folder(path))
        case .folderLook(let path, let color, let icon): .folderLook(try folder(path), color: color, icon: icon)
        case .folderOrder(let path, let place): .folderOrder(try folder(path), place: try resolved(place))
        case .noteMove(let note, let to): .noteMove(try await self.note(note), to: try folder(to))
        case .noteRename(let note, let title): .noteRename(try await self.note(note), title: title)
        case .noteTrash(let note): .noteTrash(try await self.note(note))
        case .noteRestore(let note): .noteRestore(try AgentPathPolicy.notePath(from: note.rawValue, root: lookup.root))
        case .notePin(let note, let pinned): .notePin(try await self.note(note), pinned: pinned)
        case .fileMove(let file, let to): .fileMove(try self.file(file), to: try folder(to))
        case .fileRename(let file, let name): .fileRename(try self.file(file), name: name)
        case .fileTrash(let file): .fileTrash(try self.file(file))
        }
    }

    private func folder(_ path: FolderPath) throws -> FolderPath {
        try lookup.folder(path.rawValue)
    }

    private func note(_ path: VaultPath) async throws -> VaultPath {
        try await lookup.notePath(id: path.rawValue)
    }

    private func file(_ path: VaultPath) throws -> VaultPath {
        try AgentPathPolicy.filePath(from: path.rawValue, root: lookup.root)
    }

    private func resolved(_ place: SpacePlace) throws -> SpacePlace {
        switch place {
        case .before(let other): .before(SpaceName(rawValue: try lookup.folder(other.rawValue).rawValue))
        case .after(let other): .after(SpaceName(rawValue: try lookup.folder(other.rawValue).rawValue))
        case .first, .last: place
        }
    }
}
