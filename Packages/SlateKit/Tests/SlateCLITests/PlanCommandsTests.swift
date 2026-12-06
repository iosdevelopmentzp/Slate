import ArgumentParser
import Foundation
import SlateDomain
import SlateTestSupport
import Testing
@testable import SlateCLI

@Suite(.serialized) struct PlanCommandsTests {
    private let vault: TemporaryDirectory
    private let support: TemporaryDirectory
    private let plans: TemporaryDirectory
    private let keyValues = SpyKeyValueStore()

    static let tenSteps = """
    {
      "version": 1,
      "steps": [
        { "do": "folder.new", "path": "Archive/2026" },
        { "do": "folder.move", "folder": "Work/Clients", "into": "Archive/2026" },
        { "do": "note.move", "note": "Drafts/Idea.md", "to": "Work" },
        { "do": "note.rename", "note": "Work/Idea.md", "title": "Big idea" },
        { "do": "note.pin", "note": "Work/Big idea.md" },
        { "do": "folder.look", "folder": "Work", "color": "green", "icon": "Star" },
        { "do": "folder.order", "folder": "Archive", "first": true },
        { "do": "file.rename", "file": "Work/report.pdf", "name": "summary" },
        { "do": "file.move", "file": "Work/summary.pdf", "to": "Archive" },
        { "do": "folder.rename", "folder": "Archive/2026", "name": "Y2026" }
      ]
    }
    """

    init() throws {
        vault = try TemporaryDirectory()
        support = try TemporaryDirectory()
        plans = try TemporaryDirectory()
        HistorySettings(isEnabled: false).save(to: keyValues)
        _ = try vault.write(#"{"version": 2, "spaces": [{"folder": "Drafts"}, {"folder": "Work", "color": "blue", "icon": "briefcase.fill"}], "captureSpace": "Drafts"}"#, to: ".slate/spaces.json")
        _ = try vault.write("---\nid: a\ntitle: A\n---\nSee [the idea](../../Drafts/Idea.md).\n", to: "Work/Clients/A.md")
        _ = try vault.write("---\nid: i\ntitle: Idea\n---\n", to: "Drafts/Idea.md")
        _ = try vault.write("pdf", to: "Work/report.pdf")
    }

    private func container() throws -> CLIContainer {
        var options = VaultOptions()
        options.vault = vault.url.path
        options.supportFolder = support.url.path
        return try CLIContainer(options: options, keyValues: keyValues)
    }

    private func run(_ arguments: [String]) async throws {
        let parsed = try SlateCommand.parseAsRoot(arguments + ["--vault", vault.url.path, "--support-folder", support.url.path])
        let command = try #require(parsed as? any VaultCommand)
        try await command.run(try CLIContainer(options: command.options, keyValues: keyValues))
    }

    private func plan(_ text: String) throws -> String {
        try plans.write(text, to: "plan-\(UUID().uuidString).json").path
    }

    private func listing() throws -> [String] {
        let enumerator = try #require(FileManager.default.enumerator(atPath: vault.url.path))
        return (enumerator.allObjects as? [String] ?? []).sorted()
    }

    private func spaces() async throws -> [Space] {
        try await container().ports.config.spaces().spaces
    }

    private func exists(_ path: String) -> Bool {
        FileManager.default.fileExists(atPath: vault.path(path))
    }

    @Test func checkChangesNothing() async throws {
        let before = try listing()
        let config = try String(contentsOfFile: vault.path(".slate/spaces.json"), encoding: .utf8)

        try await run(["plan", "check", try plan(Self.tenSteps), "--json"])

        #expect(try listing() == before)
        #expect(try String(contentsOfFile: vault.path(".slate/spaces.json"), encoding: .utf8) == config)
    }

    @Test func applyThenUndoGivesTheFirstTreeAgain() async throws {
        let before = try listing()
        let looks = try await spaces()

        try await run(["plan", "apply", try plan(Self.tenSteps)])

        #expect(exists("Archive/Y2026/Clients/A.md"))
        #expect(exists("Work/Big idea.md"))
        #expect(exists("Archive/summary.pdf"))
        #expect(try String(contentsOfFile: vault.path("Archive/Y2026/Clients/A.md"), encoding: .utf8).contains("../../../Work/Big%20idea.md"))
        #expect(try await spaces().map(\.folder.rawValue) == ["Archive", "Drafts", "Work"])
        #expect(try await spaces().first { $0.folder.rawValue == "Work" }?.color == .green)

        try await run(["plan", "undo"])

        let after = try await spaces()
        #expect(try listing() == before)
        #expect(after.map(\.folder) == looks.map(\.folder))
        #expect(after.map(\.color) == looks.map(\.color))
        #expect(after.map { $0.icon ?? SpaceIcon.folder.symbol } == looks.map { $0.icon ?? SpaceIcon.folder.symbol })
        #expect(try String(contentsOfFile: vault.path("Work/Clients/A.md"), encoding: .utf8).contains("](../../Drafts/Idea.md)"))
        #expect(try String(contentsOfFile: vault.path("Drafts/Idea.md"), encoding: .utf8).contains("title: Idea"))
    }

    @Test func aPlanWithOneBadStepWritesNothing() async throws {
        let before = try listing()
        let bad = """
        {"version": 1, "steps": [
          {"do": "folder.new", "path": "Archive"},
          {"do": "note.move", "note": "Drafts/Idea.md", "to": "Archive"},
          {"do": "folder.delete", "folder": "Drafts"}
        ]}
        """

        await #expect(throws: ExitCode.failure) { try await run(["plan", "apply", try plan(bad)]) }

        #expect(try listing() == before)
        await #expect(throws: PlanError.nothingToUndo) { try await run(["plan", "undo"]) }
    }

    @Test func aStepWithAMissingKeyIsRefusedBeforeAnythingRuns() async throws {
        let before = try listing()

        await #expect(throws: PlanError.missingKey(2, "note.move", "to")) {
            try await run(["plan", "apply", try plan(#"{"steps": [{"do": "folder.new", "path": "Archive"}, {"do": "note.move", "note": "Drafts/Idea.md"}]}"#)])
        }
        #expect(try listing() == before)
    }

    @Test func aNoteCanBeNamedByItsTitle() async throws {
        try await run(["plan", "apply", try plan(#"{"steps": [{"do": "note.move", "note": "Idea", "to": "Work"}]}"#)])

        #expect(exists("Work/Idea.md"))
    }

    @Test func aDryRunOfApplyAndOfUndoChangesNothing() async throws {
        let before = try listing()
        try await run(["plan", "apply", try plan(Self.tenSteps), "--dry-run"])
        #expect(try listing() == before)

        try await run(["folder", "move", "Work/Clients", "--top"])
        let moved = try listing()
        try await run(["plan", "undo", "--dry-run"])
        #expect(try listing() == moved)

        try await run(["plan", "undo"])
        #expect(try listing() == before)
    }

    @Test func aMissingPlanFileSaysSo() async throws {
        await #expect(throws: CLIError.self) { try await run(["plan", "check", plans.path("missing.json")]) }
    }
}
