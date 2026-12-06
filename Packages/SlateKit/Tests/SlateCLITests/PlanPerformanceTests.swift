import Foundation
import SlateDomain
import SlateTestSupport
import Testing
@testable import SlateCLI

@Suite(.enabled(if: ProcessInfo.processInfo.environment["SLATE_PERF_VAULT"] != nil))
struct PlanPerformanceTests {
    @Test func aPlanOfTwoHundredMovesOverAGeneratedVault() async throws {
        let source = URL(fileURLWithPath: try #require(ProcessInfo.processInfo.environment["SLATE_PERF_VAULT"]), isDirectory: true)
        let copy = try TemporaryDirectory()
        let support = try TemporaryDirectory()
        let vault = copy.url.appendingPathComponent("vault", isDirectory: true)
        try FileManager.default.copyItem(at: source, to: vault)
        let keyValues = SpyKeyValueStore()
        HistorySettings(isEnabled: false).save(to: keyValues)
        var options = VaultOptions()
        options.vault = vault.path
        options.supportFolder = support.url.path
        let container = try CLIContainer(options: options, keyValues: keyValues)
        try await container.refreshIndex()
        let notes = try FileManager.default.contentsOfDirectory(atPath: vault.appendingPathComponent("Inbox").path).filter { $0.hasSuffix(".md") }.sorted().prefix(200)
        let steps = notes.map { "{\"do\": \"note.move\", \"note\": \"Inbox/\($0)\", \"to\": \"Archive\"}" }
        let file = try copy.write("{\"version\": 1, \"steps\": [\(steps.joined(separator: ","))]}", to: "plan.json")
        let clock = ContinuousClock()

        var report = VaultEditReport(dryRun: false, steps: [])
        let applied = try await clock.measure {
            let plan = try await PlanCommand.plan(from: file.path, container: container)
            report = try await container.useCases.applyEdits.execute(plan)
        }
        let undone = try await clock.measure {
            try await container.refreshIndex()
            _ = try await container.useCases.undoPlan.execute(nil)
        }

        print("PLAN-TIMING moves=\(notes.count) apply=\(applied) undo=\(undone)")
        #expect(notes.count == 200)
        #expect(report.ok, "\(report.reason ?? "")")
    }
}
