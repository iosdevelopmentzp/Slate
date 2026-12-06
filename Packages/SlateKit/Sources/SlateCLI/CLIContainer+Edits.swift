import ArgumentParser
import Foundation
import SlateDomain

extension CLIContainer {
    var lookup: VaultLookup {
        VaultLookup(root: root, ports: ports)
    }

    func apply(_ plan: VaultEditPlan, edit: EditOptions, json: Bool) async throws {
        if edit.dryRun == false {
            try await refreshIndex()
        }
        let report = try await useCases.applyEdits.execute(plan, dryRun: edit.dryRun)
        if json {
            Swift.print(EditOutput.json(EditOutput.object(report)))
        } else {
            EditOutput.lines(report).forEach { Swift.print($0) }
        }
        guard report.ok else { throw ExitCode.failure }
    }
}
