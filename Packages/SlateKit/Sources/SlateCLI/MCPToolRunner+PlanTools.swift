import Foundation
import MCP
import SlateDomain

extension MCPToolRunner {
    func runPlanTool(_ name: String, _ arguments: MCPArguments) async throws -> String? {
        switch name {
        case "apply_plan": try await applyPlan(arguments)
        case "undo_plan": try await undoPlan(arguments)
        default: nil
        }
    }

    func applyPlan(_ arguments: MCPArguments) async throws -> String {
        let decoded = try VaultEditPlanCodec.decode(try planData(arguments))
        let plan = try await PlanReferences(lookup: lookup).resolved(decoded)
        let title = plan.steps.count == 1 ? "1 step" : "\(plan.steps.count) steps"
        guard arguments.bool("dryRun") == true else {
            let report = try await applyEdits("apply_plan", plan, title: title)
            await recordSteps("apply_plan", report)
            return json(EditOutput.object(report))
        }
        let preview = try await useCases.applyEdits.preview(plan)
        let permissions = try await permissions()
        for step in preview.steps where step.canRun {
            try permissions.check(step.edit, defaultFolder: preview.tree.defaultFolder)
        }
        return json(EditOutput.object(try await useCases.applyEdits.execute(plan, dryRun: true)))
    }

    func undoPlan(_ arguments: MCPArguments) async throws -> String {
        let applied = try await useCases.undoPlan.plan(arguments.string("id"))
        let preview = try await useCases.undoPlan.preview(applied)
        let permissions = try await permissions()
        for step in preview.steps where step.canRun {
            try permissions.check(Self.undoEdit(step.edit), defaultFolder: preview.tree.defaultFolder)
        }
        let dryRun = arguments.bool("dryRun") == true
        let report = try await useCases.undoPlan.execute(applied.id, dryRun: dryRun)
        if dryRun == false {
            await recordSteps("undo_plan", report)
        }
        return json(EditOutput.object(report))
    }

    static func undoEdit(_ edit: VaultEdit) -> VaultEdit {
        guard case .folderDelete(let folder) = edit else { return edit }
        return .folderNew(folder)
    }

    private func planData(_ arguments: MCPArguments) throws -> Data {
        guard let value = arguments.values["plan"] else { throw AgentError.missingArgument("plan") }
        if let text = value.stringValue { return Data(text.utf8) }
        return try JSONEncoder().encode(value)
    }

    private func recordSteps(_ tool: String, _ report: VaultEditReport) async {
        for step in report.steps where step.result == .done {
            await record(tool, title: "\(step.kind) \(step.from)", path: VaultPath(rawValue: Self.changedPath(step)))
        }
    }

    static func changedPath(_ step: VaultEditReport.Step) -> String {
        switch step.kind {
        case "folder.look", "folder.order", "note.pin", "note.trash", "file.trash": step.from
        default: step.to ?? step.from
        }
    }
}
