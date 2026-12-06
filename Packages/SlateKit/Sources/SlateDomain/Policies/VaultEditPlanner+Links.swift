import Foundation

extension VaultEditPlanner {
    package static func movedNotes(by plan: VaultEditPlan, in tree: VaultTree) -> [VaultPath] {
        var result: [VaultPath] = []
        var seen = Set<String>()
        for edit in plan.steps {
            for path in movedNotes(by: edit, in: tree) where seen.insert(path.rawValue.lowercased()).inserted {
                result.append(path)
            }
        }
        return result
    }

    package static func pinnedNotes(by plan: VaultEditPlan, in tree: VaultTree) -> [VaultPath] {
        plan.steps.compactMap { edit in
            guard case .notePin(let path, _) = edit else { return nil }
            return tree.note(matching: path)
        }
    }

    static func followLinks(_ moves: NoteMoveMap, renaming renamed: NoteMoveMap.Move? = nil, in tree: inout VaultTree) -> [VaultPath] {
        guard moves.isEmpty == false, tree.noteTexts.isEmpty == false else { return [] }
        var texts: [VaultPath: String] = [:]
        var changed: [VaultPath] = []
        for (path, text) in tree.noteTexts {
            let now = moves.target(of: path) ?? path
            var rewritten = text
            if let renamed, StemPolicy.isSame(path.rawValue, renamed.old.rawValue) == false {
                rewritten = WikilinkPolicy.rewrite(rewritten, from: renamed.old.stem, to: renamed.new.stem)
            }
            rewritten = NoteLinkRewritePolicy.rewrite(rewritten, at: path, now: now, moves: moves)
            if rewritten != text { changed.append(now) }
            texts[now] = rewritten
        }
        tree.noteTexts = texts
        return changed.sorted { $0.rawValue < $1.rawValue }
    }

    static func moves(from before: [VaultPath], to after: [VaultPath]) -> NoteMoveMap {
        NoteMoveMap(zip(before, after).map { NoteMoveMap.Move(old: $0, new: $1) })
    }

    private static func movedNotes(by edit: VaultEdit, in tree: VaultTree) -> [VaultPath] {
        switch edit {
        case .noteMove(let path, _), .noteRename(let path, _):
            return tree.note(matching: path).map { [$0] } ?? []
        case .folderMove(let folder, _), .folderRename(let folder, _), .folderDelete(let folder):
            guard let found = tree.folder(matching: folder) else { return [] }
            return tree.notes.filter { found.contains($0) }
        default:
            return []
        }
    }
}
