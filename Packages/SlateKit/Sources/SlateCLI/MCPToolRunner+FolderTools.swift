import Foundation
import SlateDomain

extension MCPToolRunner {
    func runFolderTool(_ name: String, _ arguments: MCPArguments) async throws -> String? {
        switch name {
        case "list_folders": try await listFolders()
        case "create_folder": try await createFolder(arguments)
        case "delete_folder": try await deleteFolder(arguments)
        case "set_folder_look": try await setFolderLook(arguments)
        case "move_folder": try await moveFolder(arguments)
        default: nil
        }
    }

    func listFolders() async throws -> String {
        let permissions = try await permissions()
        let tree = try await useCases.readTree.execute()
        let objects: [[String: Any]] = FolderListing.objects(tree).map { listed in
            var object = listed
            let path = FolderPath(rawValue: listed["path"] as? String ?? "")
            object["folder"] = path.rawValue
            object["path"] = nil
            object["writable"] = permissions.canWrite(in: path)
            return object
        }
        return json(objects)
    }

    func createFolder(_ arguments: MCPArguments) async throws -> String {
        let (folder, exists) = try await resolvedFolder(try arguments.required("folder"))
        guard exists == false else { throw VaultEditError.folderExists(folder.rawValue) }
        let report = try await applyEdits("create_folder", VaultEditPlan(.folderNew(folder)), title: folder.name)
        let made = report.steps.last?.from ?? folder.rawValue
        await record("create_folder", title: folder.name, path: VaultPath(rawValue: made))
        return answer(report, folder: made)
    }

    func deleteFolder(_ arguments: MCPArguments) async throws -> String {
        let folder = try await existingFolder(try arguments.required("folder"))
        let report = try await applyEdits("delete_folder", VaultEditPlan(.folderDelete(folder)), title: folder.name)
        await record("delete_folder", title: folder.name, path: VaultPath(rawValue: folder.rawValue))
        return answer(report, folder: folder.rawValue)
    }

    func setFolderLook(_ arguments: MCPArguments) async throws -> String {
        let folder = try await existingFolder(try arguments.required("folder"))
        let color = try arguments.string("color").map(FolderLookArguments.color)
        let icon = try arguments.string("icon").map(FolderLookArguments.icon)
        let report = try await applyEdits("set_folder_look", VaultEditPlan(.folderLook(folder, color: color, icon: icon)), title: folder.name)
        await record("set_folder_look", title: folder.name, path: VaultPath(rawValue: folder.rawValue))
        return answer(report, folder: folder.rawValue)
    }

    func moveFolder(_ arguments: MCPArguments) async throws -> String {
        let folder = try await existingFolder(try arguments.required("folder"))
        let target = try lookup.folder(try arguments.required("to"))
        var steps: [VaultEdit] = []
        var parent: FolderPath?
        if let wanted = target.parent {
            let (into, exists) = try await resolvedFolder(wanted.rawValue)
            if exists == false {
                steps.append(.folderNew(into))
            }
            parent = into
        }
        var moved = folder
        if parent != folder.parent {
            steps.append(.folderMove(folder, into: parent))
            moved = parent?.appending(folder.name) ?? FolderPath(rawValue: folder.name)
        }
        if moved.name != target.name {
            steps.append(.folderRename(moved, name: target.name))
        }
        guard steps.isEmpty == false else { return json(["from": folder.rawValue, "folder": folder.rawValue]) }
        let report = try await applyEdits("move_folder", VaultEditPlan(steps: steps), title: target.name)
        let final = report.steps.last?.to ?? folder.rawValue
        await record("move_folder", title: target.name, path: VaultPath(rawValue: final))
        var object = EditOutput.object(report)
        object["from"] = folder.rawValue
        object["folder"] = final
        return json(object)
    }

    func applyEdits(_ tool: String, _ plan: VaultEditPlan, title: String) async throws -> VaultEditReport {
        let preview = try await useCases.applyEdits.preview(plan)
        if let refused = preview.steps.first(where: { $0.canRun == false }) {
            throw EditRefused(reason: refused.refusal ?? "")
        }
        let permissions = try await permissions()
        for step in preview.steps {
            try permissions.check(step.edit, defaultFolder: preview.tree.defaultFolder)
        }
        let report = try await useCases.applyEdits.execute(plan, message: "agent: \(tool) \(title)")
        guard report.ok else { throw EditRefused(reason: report.reason ?? "") }
        return report
    }

    private func answer(_ report: VaultEditReport, folder: String) -> String {
        var object = EditOutput.object(report)
        object["folder"] = folder
        return json(object)
    }
}
