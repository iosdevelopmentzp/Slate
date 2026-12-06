import ArgumentParser
import Foundation
import SlateDomain
import SlateTestSupport
import Testing
@testable import SlateCLI

@Suite(.serialized) struct ItemCommandsTests {
    private let vault: TemporaryDirectory
    private let support: TemporaryDirectory
    private let keyValues = SpyKeyValueStore()

    init() throws {
        vault = try TemporaryDirectory()
        support = try TemporaryDirectory()
        HistorySettings(isEnabled: false).save(to: keyValues)
        _ = try vault.write(#"{"version": 2, "spaces": [{"folder": "Drafts"}, {"folder": "Work"}], "captureSpace": "Drafts"}"#, to: ".slate/spaces.json")
        _ = try vault.write("---\nid: a\ntitle: Alpha\n---\nText\n", to: "Work/Alpha.md")
        _ = try vault.write("---\nid: i\ntitle: Index\n---\nSee [[Alpha]].\n", to: "Drafts/Index.md")
        _ = try vault.write("pdf", to: "Work/report.pdf")
        try FileManager.default.createDirectory(at: vault.url.appendingPathComponent("Work/Clients"), withIntermediateDirectories: true)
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

    private func exists(_ path: String) -> Bool {
        FileManager.default.fileExists(atPath: vault.path(path))
    }

    private func text(_ path: String) throws -> String {
        try String(contentsOfFile: vault.path(path), encoding: .utf8)
    }

    private func listing() throws -> [String] {
        let enumerator = try #require(FileManager.default.enumerator(atPath: vault.url.path))
        return (enumerator.allObjects as? [String] ?? []).filter { $0.hasPrefix(".slate") == false }.sorted()
    }

    @Test func aNoteIsFoundByIdPathLinkAndTitle() async throws {
        try await run(["note", "move", "a", "--to", "Drafts"])
        try await run(["note", "move", "Drafts/Alpha.md", "--to", "Work/Clients"])
        try await run(["note", "move", "slate://note/a", "--to", "Work"])
        try await run(["note", "move", "alpha", "--to", "Drafts", "--json"])

        #expect(exists("Drafts/Alpha.md"))
        #expect(exists("Work/Alpha.md") == false)
    }

    @Test func aTitleThatTwoNotesShareIsRefusedWithBothPaths() async throws {
        _ = try vault.write("---\nid: b\ntitle: Alpha\n---\n", to: "Drafts/Alpha.md")

        await #expect(throws: CLIError.sameTitle("Alpha", ["Drafts/Alpha.md", "Work/Alpha.md"])) {
            try await run(["note", "move", "Alpha", "--to", "Work/Clients"])
        }
        #expect(CLIError.sameTitle("Alpha", ["Drafts/Alpha.md", "Work/Alpha.md"]).localizedDescription.contains("Drafts/Alpha.md, Work/Alpha.md"))
    }

    @Test func renameChangesTheTitleTheFileAndTheLinks() async throws {
        try await run(["note", "rename", "Alpha", "Beta"])

        #expect(exists("Work/Beta.md"))
        #expect(try text("Work/Beta.md").contains("title: Beta"))
        #expect(try text("Drafts/Index.md").contains("[[Beta]]"))
    }

    @Test func aTrashedNoteIsListedAndComesBack() async throws {
        try await run(["note", "trash", "Alpha"])
        let listed = TrashListing.objects(try await container().ports.trash.items())
        try await run(["trash", "list"])
        try await run(["note", "restore", "Work/Alpha.md", "--json"])

        #expect(listed.map { $0["path"] as? String } == ["Work/Alpha.md"])
        #expect(listed.map { $0["title"] as? String } == ["Alpha"])
        #expect(exists("Work/Alpha.md"))
        #expect(TrashListing.objects(try await container().ports.trash.items()).isEmpty)
    }

    @Test func pinAndUnpin() async throws {
        try await run(["note", "pin", "Alpha"])
        #expect(try text("Work/Alpha.md").contains("pinned: true"))

        try await run(["note", "pin", "Alpha", "--off"])
        #expect(try text("Work/Alpha.md").contains("pinned: true") == false)
    }

    @Test func aFileMovesAndIsRenamed() async throws {
        try await run(["file", "move", "Work/report.pdf", "--to", "Work/Clients"])
        try await run(["file", "rename", "Work/Clients/report.pdf", "summary"])

        #expect(exists("Work/Clients/summary.pdf"))
        #expect(exists("Work/report.pdf") == false)
    }

    @Test func aDryRunLeavesTheDiskAsItWas() async throws {
        let before = try listing()
        let note = try text("Work/Alpha.md")

        for arguments in [
            ["note", "move", "Alpha", "--to", "Drafts", "--dry-run"],
            ["note", "rename", "Alpha", "Beta", "--dry-run", "--json"],
            ["note", "trash", "Alpha", "--dry-run"],
            ["note", "pin", "Alpha", "--dry-run"],
            ["file", "move", "Work/report.pdf", "--to", "Drafts", "--dry-run"],
            ["file", "rename", "Work/report.pdf", "summary", "--dry-run"],
            ["file", "trash", "Work/report.pdf", "--dry-run", "--json"],
        ] {
            try await run(arguments)
        }

        #expect(try listing() == before)
        #expect(try text("Work/Alpha.md") == note)
    }

    @Test func aRefusalExitsWithAnErrorAndChangesNothing() async throws {
        let before = try listing()

        await #expect(throws: ExitCode.failure) { try await run(["note", "move", "Alpha", "--to", "Nowhere"]) }
        await #expect(throws: ExitCode.failure) { try await run(["note", "move", "Alpha", "--to", "Work"]) }
        await #expect(throws: ExitCode.failure) { try await run(["note", "restore", "Work/Gone.md", "--json"]) }
        await #expect(throws: ExitCode.failure) { try await run(["file", "rename", "Work/report.pdf", "notes.md"]) }
        await #expect(throws: (any Error).self) { try await run(["file", "trash", "Work/Alpha.md"]) }
        await #expect(throws: AgentError.noteNotFound("Gamma")) { try await run(["note", "trash", "Gamma"]) }

        #expect(try listing() == before)
    }

    @Test func theJSONAnswerOfAMoveHasTheStep() async throws {
        let report = try await container().useCases.applyEdits.execute(VaultEditPlan(.noteMove(VaultPath(rawValue: "Work/Alpha.md"), to: FolderPath(rawValue: "Drafts"))))

        let step = try #require((EditOutput.object(report)["steps"] as? [[String: Any]])?.first)
        #expect(step["do"] as? String == "note.move")
        #expect(step["from"] as? String == "Work/Alpha.md")
        #expect(step["to"] as? String == "Drafts/Alpha.md")
        #expect(step["result"] as? String == "done")
    }
}
