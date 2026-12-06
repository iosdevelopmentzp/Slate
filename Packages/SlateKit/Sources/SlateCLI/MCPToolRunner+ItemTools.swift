import Foundation
import SlateDomain

extension MCPToolRunner {
    func runItemTool(_ name: String, _ arguments: MCPArguments) async throws -> String? {
        switch name {
        case "move_file": try await moveFile(arguments)
        default: nil
        }
    }

    func moveNote(_ arguments: MCPArguments) async throws -> String {
        let path = try await notePath(id: try arguments.required("id"))
        let (folder, exists) = try await resolvedFolder(try arguments.required("folder"))
        let current = try await document(at: path)
        guard path.folder != folder.rawValue else {
            try await permissions().check(.noteMove(path, to: folder), defaultFolder: try await ports.config.spaces().captureSpace)
            return json(["id": current.id.rawValue, "path": path.rawValue, "hash": current.hash.rawValue])
        }
        let steps: [VaultEdit] = (exists ? [] : [.folderNew(folder)]) + [.noteMove(path, to: folder)]
        let report = try await applyEdits("move_note", VaultEditPlan(steps: steps), title: current.title)
        let target = try await pathAfter(report, id: current.id)
        let removed = await removeIfEmpty(path.folderPath)
        let moved = try await document(at: target)
        await record("move_note", title: moved.title, path: target)
        var answer: [String: Any] = ["id": moved.id.rawValue, "path": target.rawValue, "hash": moved.hash.rawValue]
        if exists == false {
            answer["createdFolder"] = folder.rawValue
        }
        answer["removedFolder"] = removed?.rawValue
        return json(answer)
    }

    func renameNote(_ arguments: MCPArguments) async throws -> String {
        let path = try await notePath(id: try arguments.required("id"))
        let title = try arguments.required("title").trimmingCharacters(in: .whitespacesAndNewlines)
        guard title.isEmpty == false else { throw AgentError.missingArgument("title") }
        let current = try await document(at: path)
        let report = try await applyEdits("rename_note", VaultEditPlan(.noteRename(path, title: title)), title: title)
        let target = try await pathAfter(report, id: current.id)
        let saved = try await document(at: target)
        await record("rename_note", title: saved.title, path: target)
        return json([
            "id": saved.id.rawValue,
            "title": saved.title,
            "path": target.rawValue,
            "hash": saved.hash.rawValue,
            "changedLinks": (report.steps.first?.linksChanged ?? []).map(\.rawValue),
        ])
    }

    func trashNote(_ arguments: MCPArguments) async throws -> String {
        let path = try await notePath(id: try arguments.required("id"))
        let title = try await document(at: path).title
        _ = try await applyEdits("trash_note", VaultEditPlan(.noteTrash(path)), title: title)
        await record("trash_note", title: title, path: path)
        return "Moved \(title) to the Trash. The owner can restore it in Slate for 30 days."
    }

    func listTrash() async throws -> String {
        json(TrashListing.objects(try await ports.trash.items()))
    }

    func restoreNote(_ arguments: MCPArguments) async throws -> String {
        let wanted = try arguments.required("path").trimmingCharacters(in: .whitespacesAndNewlines)
        let items = try await ports.trash.items().filter(\.originalPath.isNote)
        let matching = items.filter { $0.originalPath.rawValue.caseInsensitiveCompare(wanted) == .orderedSame }
        guard let item = matching.max(by: { $0.trashedAt < $1.trashedAt }) else { throw AgentError.notInTrash(wanted) }
        let report = try await applyEdits("restore_note", VaultEditPlan(.noteRestore(item.originalPath)), title: item.originalPath.stem)
        let document = try await document(at: VaultPath(rawValue: report.steps.last?.to ?? item.originalPath.rawValue))
        await record("restore_note", title: document.title, path: document.path)
        return json(["id": document.id.rawValue, "title": document.title, "path": document.path.rawValue, "hash": document.hash.rawValue])
    }

    func trashFile(_ arguments: MCPArguments) async throws -> String {
        let path = try AgentPathPolicy.filePath(from: try arguments.required("path"), root: root)
        _ = try await applyEdits("trash_file", VaultEditPlan(.fileTrash(path)), title: path.fileName)
        await record("trash_file", title: path.fileName, path: path)
        return "Moved \(path.fileName) to the macOS Trash. The owner can put it back from there."
    }

    func moveFile(_ arguments: MCPArguments) async throws -> String {
        let path = try AgentPathPolicy.filePath(from: try arguments.required("path"), root: root)
        let name = arguments.string("name")
        var wanted: (folder: FolderPath, exists: Bool)?
        if let raw = arguments.string("folder") {
            wanted = try await resolvedFolder(raw)
        }
        guard name != nil || wanted != nil else { throw AgentError.missingArgument("folder or name") }
        var steps: [VaultEdit] = []
        var current = path
        if let (folder, exists) = wanted, folder.rawValue != path.folder {
            if exists == false {
                steps.append(.folderNew(folder))
            }
            steps.append(.fileMove(path, to: folder))
            current = VaultPath(rawValue: "\(folder.rawValue)/\(path.fileName)")
        }
        if let name {
            steps.append(.fileRename(current, name: name))
        }
        guard steps.isEmpty == false else { throw VaultEditError.alreadyThere(path.rawValue) }
        let report = try await applyEdits("move_file", VaultEditPlan(steps: steps), title: path.fileName)
        let target = VaultPath(rawValue: report.steps.last?.to ?? path.rawValue)
        await record("move_file", title: target.fileName, path: target)
        var answer = EditOutput.object(report)
        answer["from"] = path.rawValue
        answer["path"] = target.rawValue
        if let (folder, exists) = wanted, exists == false {
            answer["createdFolder"] = folder.rawValue
        }
        return json(answer)
    }

    private func pathAfter(_ report: VaultEditReport, id: NoteID) async throws -> VaultPath {
        if let summary = try await ports.index.summary(id: id) {
            return summary.path
        }
        return VaultPath(rawValue: report.steps.last?.to ?? "")
    }

    private func removeIfEmpty(_ folder: FolderPath?) async -> FolderPath? {
        guard let folder, folder.isSpace == false,
              (try? await ports.files.fileNames(inFolder: folder.rawValue).isEmpty) == true,
              (try? await ports.files.folders().contains { $0.parent == folder }) == false
        else { return nil }
        guard (try? await ports.files.removeFolder(folder)) != nil else { return nil }
        return folder
    }
}
