import Foundation

package struct ApplyVaultEditsUseCase: Sendable {
    let readTree: ReadVaultTreeUseCase
    let steps: VaultEditSteps
    let snapshot: SnapshotHistoryUseCase

    package func preview(_ plan: VaultEditPlan) async throws -> VaultEditPreview {
        VaultEditPlanner.preview(plan, tree: try await readTree.execute(for: plan))
    }

    package func execute(_ plan: VaultEditPlan, dryRun: Bool = false, message: String? = nil) async throws -> VaultEditReport {
        let preview = try await preview(plan)
        guard preview.canRun else {
            return VaultEditReport(dryRun: dryRun, steps: preview.steps.map { VaultEditReport.Step($0, result: $0.canRun ? .notRun : .refused) })
        }
        guard dryRun == false else {
            return VaultEditReport(dryRun: true, steps: preview.steps.map { VaultEditReport.Step($0, result: .wouldRun) })
        }
        let versions: VaultEditReport.Versions = await snapshot.isOn() ? .kept : .off
        _ = try? await snapshot.execute(push: false)
        var report = VaultEditReport(dryRun: false, steps: [], versions: versions)
        var failed = false
        for step in preview.steps {
            guard failed == false else {
                report.steps.append(VaultEditReport.Step(step, result: .notRun))
                continue
            }
            do {
                var done = VaultEditReport.Step(step, result: .done)
                if let linksChanged = try await steps.run(step.edit) {
                    done.linksChanged = linksChanged
                }
                report.steps.append(done)
            } catch {
                failed = true
                report.steps.append(VaultEditReport.Step(step, result: .refused, reason: error.localizedDescription))
            }
        }
        _ = try? await snapshot.execute(push: false, message: message ?? Self.message(for: report))
        return report
    }

    static func message(for report: VaultEditReport) -> String {
        let done = report.steps.filter { $0.result == .done }
        guard let first = done.first else { return "slate: nothing changed" }
        guard done.count == 1 else { return "slate: \(done.count) changes" }
        return "slate: \(first.kind) \(first.from)"
    }
}
