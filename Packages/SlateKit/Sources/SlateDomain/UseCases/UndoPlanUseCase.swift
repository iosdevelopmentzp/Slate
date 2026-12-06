import Foundation

package struct UndoPlanUseCase: Sendable {
    let log: any AppliedPlanLog
    let readTree: ReadVaultTreeUseCase
    let apply: ApplyVaultEditsUseCase
    let snapshot: SnapshotHistoryUseCase

    package func plan(_ id: String?) async throws -> AppliedPlan {
        let plans = try await log.plans()
        guard let id else {
            guard let last = plans.last else { throw PlanError.nothingToUndo }
            return last
        }
        guard let found = plans.first(where: { $0.id == id }) else { throw PlanError.noPlan(id, kept: plans.map(\.id)) }
        return found
    }

    package func preview(_ applied: AppliedPlan) async throws -> VaultEditPreview {
        let plan = VaultEditPlan(steps: applied.reverse)
        return VaultEditPlanner.preview(plan, tree: try await readTree.execute(for: plan), undoing: true)
    }

    package func execute(_ id: String?, dryRun: Bool = false) async throws -> VaultEditReport {
        let applied = try await plan(id)
        let preview = try await preview(applied)
        let skipped = { (step: VaultEditPreview.Step) in VaultEditReport.Step(step, result: .skipped) }
        guard dryRun == false else {
            return VaultEditReport(dryRun: true, steps: preview.steps.map { $0.canRun ? VaultEditReport.Step($0, result: .wouldRun) : skipped($0) }, undone: applied.id)
        }
        let versions: VaultEditReport.Versions = await snapshot.isOn() ? .kept : .off
        _ = try? await snapshot.execute(push: false)
        var report = VaultEditReport(dryRun: false, steps: [], versions: versions, undone: applied.id)
        var failed = false
        for step in preview.steps {
            guard step.canRun else {
                report.steps.append(skipped(step))
                continue
            }
            guard failed == false else {
                report.steps.append(VaultEditReport.Step(step, result: .notRun))
                continue
            }
            failed = await apply.run([step], into: &report).isEmpty
        }
        _ = try? await snapshot.execute(push: false, message: "slate: undo plan \(applied.id)")
        if failed == false {
            try? await log.remove(applied.id)
        }
        return report
    }
}
