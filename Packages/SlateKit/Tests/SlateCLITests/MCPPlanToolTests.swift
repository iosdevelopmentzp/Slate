import Foundation
import MCP
import SlateData
import SlateDomain
import SlateTestSupport
import Testing
@testable import SlateCLI

@Suite(.serialized) struct MCPPlanToolTests {
    private let vault: TemporaryDirectory
    private let support: TemporaryDirectory
    private let keyValues = SpyKeyValueStore()
    private let ports: Ports
    private let runner: MCPToolRunner

    init() throws {
        vault = try TemporaryDirectory()
        support = try TemporaryDirectory()
        _ = try vault.write(#"{"version": 2, "spaces": [{"folder": "Notes"}, {"folder": "Work"}], "captureSpace": "Notes"}"#, to: ".slate/spaces.json")
        _ = try vault.write(#"{"version": 1, "writableFolders": ["Notes"]}"#, to: ".slate/agents.json")
        _ = try vault.write("---\nid: a\ntitle: A\n---\n", to: "Notes/A.md")
        _ = try vault.write("---\nid: b\ntitle: B\n---\n", to: "Notes/B.md")
        _ = try vault.write("---\nid: w\ntitle: W\n---\n", to: "Work/W.md")
        HistorySettings(isEnabled: false).save(to: keyValues)
        ports = try Ports.live(root: vault.url, support: support.url, keyValues: keyValues, recorder: NoopRecorder())
        runner = MCPToolRunner(root: vault.url, ports: ports, useCases: UseCases(ports: ports)) { _ in }
    }

    private func call(_ tool: String, _ arguments: [String: Value] = [:]) async -> (text: String, isError: Bool) {
        let result = await runner.call(tool, arguments: arguments)
        let text = result.content.compactMap { content -> String? in
            guard case .text(let text, _, _) = content else { return nil }
            return text
        }.joined()
        return (text, result.isError ?? false)
    }

    private func object(_ text: String) throws -> [String: Any] {
        try #require(try JSONSerialization.jsonObject(with: Data(text.utf8)) as? [String: Any])
    }

    private func exists(_ path: String) -> Bool {
        FileManager.default.fileExists(atPath: vault.path(path))
    }

    private func plan(_ steps: [Value]) -> [String: Value] {
        ["plan": ["version": 1, "steps": .array(steps)]]
    }

    @Test func aPlanInAllowedFoldersRunsAndUndoPutsItBack() async throws {
        let arguments = plan([
            ["do": "folder.new", "path": "Notes/Archive"],
            ["do": "note.move", "note": "A", "to": "Notes/Archive"],
            ["do": "note.move", "note": "Notes/B.md", "to": "Notes/Archive"],
        ])

        let checked = await call("apply_plan", arguments.merging(["dryRun": true]) { $1 })
        #expect(checked.isError == false, "\(checked.text)")
        #expect(try object(checked.text)["dryRun"] as? Bool == true)
        #expect(exists("Notes/Archive") == false)

        let applied = await call("apply_plan", arguments)
        #expect(applied.isError == false, "\(applied.text)")
        let undo = try #require(try object(applied.text)["undo"] as? String)
        #expect(exists("Notes/Archive/A.md"))
        #expect(try await ports.agentChanges.changes(after: .distantPast).count == 3)

        let undone = await call("undo_plan", ["id": .string(undo)])
        #expect(undone.isError == false, "\(undone.text)")
        #expect(try object(undone.text)["undone"] as? String == undo)
        #expect(exists("Notes/A.md"))
        #expect(exists("Notes/B.md"))
        #expect(exists("Notes/Archive") == false)
    }

    @Test func oneStepOutsideTheAllowedFoldersRefusesTheWholePlan() async throws {
        let answer = await call("apply_plan", plan([
            ["do": "folder.new", "path": "Notes/Archive"],
            ["do": "note.move", "note": "Notes/A.md", "to": "Work"],
        ]))

        #expect(answer.isError)
        #expect(answer.text.contains("Work"))
        #expect(exists("Notes/A.md"))
        #expect(exists("Notes/Archive") == false)
    }

    @Test func aDryRunIsRefusedTooWhenAStepIsOutsideTheAllowedFolders() async throws {
        let answer = await call("apply_plan", plan([["do": "folder.look", "folder": "Work", "color": "green"]]).merging(["dryRun": true]) { $1 })

        #expect(answer.isError)
    }

    @Test func aPlanAsJSONTextWorksToo() async throws {
        let answer = await call("apply_plan", ["plan": .string(#"{"steps": [{"do": "folder.new", "path": "Notes/Archive"}]}"#)])

        #expect(answer.isError == false, "\(answer.text)")
        #expect(exists("Notes/Archive"))
    }

    @Test func aBadPlanNamesTheStep() async throws {
        let answer = await call("apply_plan", plan([["do": "folder.copy", "folder": "Notes"]]))

        #expect(answer.isError)
        #expect(answer.text.hasPrefix("Step 1: folder.copy is not a step of Slate."))
    }

    @Test func undoOfAFolderThePlanMadeNeedsNoTrashPermission() async throws {
        _ = await call("create_folder", ["folder": "Notes/Archive"])

        let undone = await call("undo_plan")

        #expect(undone.isError == false, "\(undone.text)")
        #expect(exists("Notes/Archive") == false)
    }

    @Test func withoutAPlanUndoSaysSo() async {
        let answer = await call("undo_plan")

        #expect(answer.isError)
        #expect(answer.text == PlanError.nothingToUndo.localizedDescription)
    }
}
