import ArgumentParser
import Foundation
import SlateDomain
import SlateTestSupport
import Testing
@testable import SlateCLI

@Suite(.serialized) struct FolderCommandsTests {
    private let vault: TemporaryDirectory
    private let support: TemporaryDirectory
    private let keyValues = SpyKeyValueStore()

    init() throws {
        vault = try TemporaryDirectory()
        support = try TemporaryDirectory()
        HistorySettings(isEnabled: false).save(to: keyValues)
        _ = try vault.write(#"{"version": 2, "spaces": [{"folder": "Drafts"}, {"folder": "Work", "color": "blue"}], "captureSpace": "Drafts"}"#, to: ".slate/spaces.json")
        _ = try vault.write("---\nid: a\ntitle: A\n---\nText\n", to: "Work/Clients/A.md")
        _ = try vault.write("---\nid: i\ntitle: Idea\n---\n", to: "Drafts/Idea.md")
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


    private func listing() throws -> [String] {
        let enumerator = try #require(FileManager.default.enumerator(atPath: vault.url.path))
        return (enumerator.allObjects as? [String] ?? []).sorted()
    }

    @Test func newMakesTheFolderAndItsParent() async throws {
        try await run(["folder", "new", "Archive/2026"])

        #expect(exists("Archive/2026"))
        #expect(try await container().ports.config.spaces().space(SpaceName(rawValue: "Archive")) != nil)
    }

    @Test func renameAndMoveTakeTheNotesAlong() async throws {
        try await run(["folder", "rename", "work/clients", "People"])
        try await run(["folder", "move", "Work/People", "--top"])

        #expect(exists("People/A.md"))
        #expect(try await container().ports.config.spaces().spaces.map(\.folder.rawValue) == ["Drafts", "Work", "People"])
    }

    @Test func deleteGivesTheNotesToTheParent() async throws {
        try await run(["folder", "delete", "Work/Clients"])

        #expect(exists("Work/A.md"))
        #expect(exists("Work/Clients") == false)
    }

    @Test func colourIconAndOrderAreSaved() async throws {
        try await run(["folder", "color", "work", "Green"])
        try await run(["folder", "icon", "Work", "Star"])
        try await run(["folder", "order", "Work", "--first", "--json"])

        let config = try await container().ports.config.spaces()
        #expect(config.spaces.map(\.folder.rawValue) == ["Work", "Drafts"])
        #expect(config.space(SpaceName(rawValue: "Work"))?.color == .green)
        #expect(config.space(SpaceName(rawValue: "Work"))?.icon == "star.fill")
    }

    @Test func anUnknownColourOrIconIsAnErrorThatChangesNothing() async throws {
        let before = try listing()

        await #expect(throws: VaultEditError.unknownColor("gold")) { try await run(["folder", "color", "Work", "gold"]) }
        await #expect(throws: VaultEditError.unknownIcon("rocket")) { try await run(["folder", "icon", "Work", "rocket"]) }

        #expect(try listing() == before)
    }

    @Test func aDryRunLeavesTheDiskAsItWas() async throws {
        let before = try listing()
        let config = try String(contentsOfFile: vault.path(".slate/spaces.json"), encoding: .utf8)

        for arguments in [
            ["folder", "new", "Archive", "--dry-run"],
            ["folder", "rename", "Work", "Office", "--dry-run"],
            ["folder", "move", "Work/Clients", "--top", "--dry-run", "--json"],
            ["folder", "delete", "Work", "--dry-run"],
            ["folder", "color", "Work", "red", "--dry-run"],
            ["folder", "icon", "Work", "book.fill", "--dry-run"],
            ["folder", "order", "Work", "--before", "Drafts", "--dry-run"],
        ] {
            try await run(arguments)
        }

        #expect(try listing() == before)
        #expect(try String(contentsOfFile: vault.path(".slate/spaces.json"), encoding: .utf8) == config)
    }

    @Test func aRefusalExitsWithAnErrorAndChangesNothing() async throws {
        let before = try listing()

        await #expect(throws: ExitCode.failure) { try await run(["folder", "delete", "Drafts"]) }
        await #expect(throws: ExitCode.failure) { try await run(["folder", "move", "Drafts", "--into", "Work", "--json"]) }
        await #expect(throws: ExitCode.failure) { try await run(["folder", "color", "Work/Clients", "red"]) }

        #expect(try listing() == before)
    }

    @Test func moveNeedsIntoOrTop() {
        #expect(throws: (any Error).self) { try SlateCommand.parseAsRoot(["folder", "move", "Work"]) }
        #expect(throws: (any Error).self) { try SlateCommand.parseAsRoot(["folder", "move", "Work", "--into", "Drafts", "--top"]) }
        #expect(throws: (any Error).self) { try SlateCommand.parseAsRoot(["folder", "order", "Work", "--first", "--last"]) }
    }

    @Test func theJSONAnswerHasTheKeysOfAStep() async throws {
        let report = try await container().useCases.applyEdits.execute(VaultEditPlan(.folderMove(FolderPath(rawValue: "Work/Clients"), into: FolderPath(rawValue: "Drafts"))))

        let object = EditOutput.object(report)
        #expect(object["ok"] as? Bool == true)
        #expect(object["dryRun"] as? Bool == false)
        #expect(object["versions"] as? String == "off")
        let step = try #require((object["steps"] as? [[String: Any]])?.first)
        #expect(step["do"] as? String == "folder.move")
        #expect(step["from"] as? String == "Work/Clients")
        #expect(step["to"] as? String == "Drafts/Clients")
        #expect(step["result"] as? String == "done")
        #expect(step["notes"] as? Int == 1)
        #expect(step["files"] as? Int == 0)
        #expect(step["linksChanged"] as? [String] == [])
    }

    @Test func aRefusedStepSaysWhyInTheAnswer() async throws {
        let report = try await container().useCases.applyEdits.execute(VaultEditPlan(.folderDelete(FolderPath(rawValue: "Drafts"))))

        let step = try #require((EditOutput.object(report)["steps"] as? [[String: Any]])?.first)
        #expect(EditOutput.object(report)["ok"] as? Bool == false)
        #expect(step["result"] as? String == "refused")
        #expect(step["reason"] as? String == VaultError.defaultFolder("Drafts").localizedDescription)
        #expect(EditOutput.lines(report).last == "Nothing was changed.")
    }

    @Test func theListGivesTheLookPlaceAndFlags() async throws {
        let objects = FolderListing.objects(try await container().useCases.readTree.execute())

        #expect(objects.map { $0["path"] as? String } == ["Drafts", "Work", "Work/Clients"])
        #expect(objects.map { $0["position"] as? Int } == [1, 2, nil])
        #expect(objects.map { $0["default"] as? Bool } == [true, false, false])
        #expect(objects.map { $0["notes"] as? Int } == [1, 1, 1])
        #expect(objects[1]["color"] as? String == "blue")
        #expect(objects[2]["color"] == nil)
        try await run(["folder", "list"])
        try await run(["folder", "list", "--json"])
    }
}
