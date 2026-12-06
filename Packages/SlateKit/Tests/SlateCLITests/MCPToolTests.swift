import Foundation
import MCP
import SlateData
import SlateDomain
import SlateTestSupport
import Testing
@testable import SlateCLI

@Suite(.serialized) struct MCPToolTests {
    private let vault: TemporaryDirectory
    private let support: TemporaryDirectory
    private let keyValues = SpyKeyValueStore()
    private let opened = OpenedURLs()
    private let ports: Ports
    private let runner: MCPToolRunner

    static let png = Data([0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A] + [UInt8](repeating: 1, count: 24))

    init() throws {
        vault = try TemporaryDirectory()
        support = try TemporaryDirectory()
        for folder in ["Notes", "Work/Clients", ".slate", "_attachments"] {
            try FileManager.default.createDirectory(at: vault.url.appendingPathComponent(folder), withIntermediateDirectories: true)
        }
        _ = try vault.write(#"{"version": 1, "writableFolders": ["Notes"]}"#, to: ".slate/agents.json")
        HistorySettings(isEnabled: false).save(to: keyValues)
        ports = try Ports.live(root: vault.url, support: support.url, keyValues: keyValues, recorder: NoopRecorder())
        let opened = opened
        runner = MCPToolRunner(root: vault.url, ports: ports, useCases: UseCases(ports: ports)) { url in opened.append(url) }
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

    private func array(_ text: String) throws -> [[String: Any]] {
        try #require(try JSONSerialization.jsonObject(with: Data(text.utf8)) as? [[String: Any]])
    }

    private func file(_ path: String) throws -> String {
        try String(contentsOf: vault.url.appendingPathComponent(path), encoding: .utf8)
    }

    private func allow(_ permissions: AgentPermissions) async throws {
        try await ports.config.saveAgentPermissions(permissions)
    }

    @discardableResult
    private func create(_ title: String, in folder: String = "Notes", body: String = "First line") async throws -> String {
        let answer = await call("create_note", ["folder": .string(folder), "title": .string(title), "body": .string(body)])
        #expect(answer.isError == false, "\(answer.text)")
        return try object(answer.text)["id"] as? String ?? ""
    }

    @Test func theCatalogKeepsItsToolNames() {
        #expect(MCPToolCatalog.tools.map(\.name) == [
            "list_folders", "list_notes", "search_notes", "read_note", "read_section", "list_backlinks", "create_note", "append_to_note",
            "replace_in_note", "update_section", "update_note", "batch_edit", "move_note", "rename_note", "trash_note", "list_trash", "restore_note",
            "move_folder", "attach_image", "open_in_slate",
            "project_context", "start_task", "set_task_status", "list_questions", "answer_question", "set_plan_item", "log_progress", "add_file", "list_files",
            "read_file", "replace_in_file", "update_file", "trash_file", "save_version",
            "create_folder", "delete_folder", "set_folder_look", "move_file",
            "apply_plan", "undo_plan",
            "slate_guide",
        ])
        #expect(MCPToolCatalog.tools.allSatisfy { ($0.description ?? "").isEmpty == false })
    }

    private func put(_ text: String, at path: String) throws {
        let url = vault.url.appendingPathComponent(path)
        try FileManager.default.createDirectory(at: url.deletingLastPathComponent(), withIntermediateDirectories: true)
        try Data(text.utf8).write(to: url)
    }

    @Test func readFileGivesTheTextAndAHashOfATextFile() async throws {
        try put("let a = 1\n", at: "Notes/App.swift")

        let answer = try object(await call("read_file", ["path": "Notes/App.swift"]).text)

        #expect(answer["kind"] as? String == "text")
        #expect(answer["text"] as? String == "let a = 1\n")
        #expect((answer["hash"] as? String)?.isEmpty == false)
        #expect(answer["size"] as? Int == 10)
    }

    @Test func readFileOfAnotherFileGivesOnlyItsFacts() async throws {
        try put("png", at: "Notes/shot.png")

        let answer = try object(await call("read_file", ["path": "Notes/shot.png"]).text)

        #expect(answer["kind"] as? String == "other")
        #expect(answer["text"] == nil)
    }

    @Test func readFileRefusesNotesAndPathsOutside() async throws {
        try await create("Plan")

        let note = await call("read_file", ["path": "Notes/Plan.md"])
        let outside = await call("read_file", ["path": "../secret.txt"])
        let missing = await call("read_file", ["path": "Notes/gone.txt"])

        #expect(note.isError)
        #expect(note.text.contains("read_note"))
        #expect(outside.isError)
        #expect(missing.isError)
    }

    @Test func replaceInFileChangesOnePlace() async throws {
        try put("let a = 1\nlet b = 2\n", at: "Notes/App.swift")

        let answer = await call("replace_in_file", ["path": "Notes/App.swift", "old": "a = 1", "new": "a = 3"])

        #expect(answer.isError == false, "\(answer.text)")
        #expect(try file("Notes/App.swift") == "let a = 3\nlet b = 2\n")
    }

    @Test func updateFileNeedsTheCurrentHash() async throws {
        try put("old", at: "Notes/a.txt")
        let hash = try object(await call("read_file", ["path": "Notes/a.txt"]).text)["hash"] as? String ?? ""
        try put("changed outside", at: "Notes/a.txt")

        let stale = await call("update_file", ["path": "Notes/a.txt", "text": "mine", "expectedHash": .string(hash)])
        let fresh = try object(await call("read_file", ["path": "Notes/a.txt"]).text)["hash"] as? String ?? ""
        let written = await call("update_file", ["path": "Notes/a.txt", "text": "mine", "expectedHash": .string(fresh)])

        #expect(stale.isError)
        #expect(written.isError == false, "\(written.text)")
        #expect(try file("Notes/a.txt") == "mine")
    }

    @Test func fileWritesKeepToTheAllowedFoldersAndToText() async throws {
        try put("x", at: "Work/a.txt")
        try put("png", at: "Notes/shot.png")

        let locked = await call("replace_in_file", ["path": "Work/a.txt", "old": "x", "new": "y"])
        let image = await call("replace_in_file", ["path": "Notes/shot.png", "old": "png", "new": "y"])

        #expect(locked.isError)
        #expect(image.isError)
        #expect(image.text.contains("not a text file"))
        #expect(try file("Work/a.txt") == "x")
    }

    @Test func searchNotesFindsFilesAfterTheNotes() async throws {
        try await create("Player", body: "the audio player")
        try put("crash in the player", at: "Notes/crash.log")

        let results = try array(await call("search_notes", ["query": "player"]).text)

        #expect(results.first?["title"] as? String == "Player")
        #expect(results.last?["kind"] as? String == "file")
        #expect(results.last?["path"] as? String == "Notes/crash.log")
    }

    @Test func addFileWithSlashesInTheNameMakesTheSubFolders() async throws {
        let answer = await call("add_file", ["folder": "Notes", "base64": .string(Data("let a = 1".utf8).base64EncodedString()), "name": "Resources/Runs/01 Cold/X.swift"])

        #expect(answer.isError == false, "\(answer.text)")
        #expect(try object(answer.text)["path"] as? String == "Notes/Resources/Runs/01 Cold/X.swift")
        #expect(try object(answer.text)["createdFolder"] as? String == "Notes/Resources/Runs/01 Cold")
        #expect(try file("Notes/Resources/Runs/01 Cold/X.swift") == "let a = 1")
    }

    @Test func folderArgumentsTakeTheAbsolutePathAndTheFolderLink() async throws {
        try await create("Groceries")
        let absolute = vault.url.appendingPathComponent("Notes").path
        let data = Value.string(Data("x".utf8).base64EncodedString())

        let byPath = try array(await call("list_notes", ["folder": .string(absolute + "/")]).text)
        let byLink = try array(await call("list_notes", ["folder": "slate://folder?path=Notes"]).text)
        let added = await call("add_file", ["folder": .string(absolute), "base64": data, "name": "x.txt"])

        #expect(byPath.map { $0["title"] as? String } == ["Groceries"])
        #expect(byLink.map { $0["title"] as? String } == ["Groceries"])
        #expect(try object(added.text)["path"] as? String == "Notes/x.txt")
    }

    @Test func addFileMakesAMissingFolderOnlyWhereAgentsMayWrite() async throws {
        let data = Value.string(Data("x".utf8).base64EncodedString())

        let made = await call("add_file", ["folder": "Notes/New", "base64": data, "name": "a.txt"])
        let locked = await call("add_file", ["folder": "Work/New", "base64": data, "name": "a.txt"])
        let escaping = await call("add_file", ["folder": "Notes", "base64": data, "name": "../../a.txt"])

        #expect(made.isError == false, "\(made.text)")
        #expect(try file("Notes/New/a.txt") == "x")
        #expect(locked.isError)
        #expect(escaping.isError)
        #expect(FileManager.default.fileExists(atPath: vault.url.appendingPathComponent("Work/New").path) == false)
    }

    @Test func aMarkdownFileWithoutAHeaderIsMarkedAsAPlainFile() async throws {
        try await create("Plan")
        try put("# Report\n\nRun 1", at: "Notes/report.md")

        let notes = try array(await call("list_notes").text)

        #expect(notes.first { $0["title"] as? String == "Plan" }?["plainFile"] == nil)
        #expect(notes.first { ($0["path"] as? String) == "Notes/report.md" }?["plainFile"] as? Bool == true)
    }

    @Test func renameNoteChangesTheTitleTheFileAndTheLinks() async throws {
        let id = try await create("Figma to UI")
        try await create("Index", body: "See [[Figma to UI]]")

        let answer = await call("rename_note", ["id": .string(id), "title": "Design to code"])

        #expect(answer.isError == false, "\(answer.text)")
        #expect(try object(answer.text)["path"] as? String == "Notes/Design to code.md")
        #expect(try file("Notes/Index.md").contains("[[Design to code]]"))
        #expect(try object(answer.text)["changedLinks"] as? [String] == ["Notes/Index.md"])
        #expect(FileManager.default.fileExists(atPath: vault.url.appendingPathComponent("Notes/Figma to UI.md").path) == false)
    }

    @Test func trashFileNeedsTheOwnersPermission() async throws {
        try put("x", at: "Notes/extra.swift")

        let refused = await call("trash_file", ["path": "Notes/extra.swift"])
        try await allow(AgentPermissions(writableFolders: ["Notes"], allowTrash: true))
        let note = await call("trash_file", ["path": "Notes/Plan.md"])

        #expect(refused.isError)
        #expect(note.isError)
        #expect(FileManager.default.fileExists(atPath: vault.url.appendingPathComponent("Notes/extra.swift").path))
    }

    @Test func moveFileMovesAndRenamesAFileWhereAgentsMayWrite() async throws {
        try put("x", at: "Notes/report.pdf")
        try put("y", at: "Notes/other.pdf")

        let moved = await call("move_file", ["path": "Notes/report.pdf", "folder": "Notes/Archive", "name": "summary"])
        let renamed = await call("move_file", ["path": "Notes/other.pdf", "name": "kept.pdf"])
        let locked = await call("move_file", ["path": "Notes/kept.pdf", "folder": "Work"])
        let nothing = await call("move_file", ["path": "Notes/kept.pdf"])

        #expect(moved.isError == false, "\(moved.text)")
        let answer = try object(moved.text)
        #expect(answer["path"] as? String == "Notes/Archive/summary.pdf")
        #expect(answer["from"] as? String == "Notes/report.pdf")
        #expect(answer["createdFolder"] as? String == "Notes/Archive")
        #expect((answer["steps"] as? [[String: Any]])?.map { $0["do"] as? String } == ["folder.new", "file.move", "file.rename"])
        #expect(try file("Notes/Archive/summary.pdf") == "x")
        #expect(try object(renamed.text)["path"] as? String == "Notes/kept.pdf")
        #expect(locked.isError)
        #expect(nothing.isError)
        #expect(FileManager.default.fileExists(atPath: vault.path("Notes/kept.pdf")))
    }

    @Test func moveNoteIntoItsOwnFolderChangesNothing() async throws {
        let id = try await create("Groceries")

        let answer = await call("move_note", ["id": .string(id), "folder": "notes"])

        #expect(answer.isError == false, "\(answer.text)")
        #expect(try object(answer.text)["path"] as? String == "Notes/Groceries.md")
    }

    @Test func listFoldersCountsNotesAndSaysWhereAgentsMayWrite() async throws {
        try await create("Groceries")

        let folders = try array(await call("list_folders").text)

        #expect(folders.map { $0["folder"] as? String } == ["Notes", "Work", "Work/Clients"])
        #expect(folders.map { $0["notes"] as? Int } == [1, 0, 0])
        #expect(folders.map { $0["writable"] as? Bool } == [true, false, false])
        #expect(folders.map { $0["position"] as? Int } == [1, 2, nil])
        #expect(folders.map { $0["project"] as? Bool } == [false, false, false])
        #expect(folders.map { $0["default"] as? Bool } == [true, false, false])
        #expect(folders.first?["color"] as? String == "blue")
        #expect(folders.last?["icon"] == nil)
    }

    @Test func createNoteWritesAHeaderAndRecordsTheChange() async throws {
        let id = try await create("Groceries", body: "Milk")

        let text = try file("Notes/Groceries.md")
        #expect(text.contains("id: \(id)"))
        #expect(text.contains("title: Groceries"))
        #expect(text.hasSuffix("---\nMilk\n"))
        let changes = try await ports.agentChanges.changes(after: .distantPast)
        #expect(changes.map(\.tool) == ["create_note"])
        #expect(changes.map(\.title) == ["Groceries"])
    }

    @Test func createNoteInAForbiddenFolderIsRefusedAndWritesNothing() async throws {
        let answer = await call("create_note", ["folder": "Work", "title": "Plan"])

        #expect(answer.isError)
        #expect(answer.text.hasPrefix("Agents may not change notes in Work. Allowed: Notes."))
        #expect(FileManager.default.fileExists(atPath: vault.path("Work/Plan.md")) == false)
        #expect(try await ports.agentChanges.changes(after: .distantPast).isEmpty)
    }

    @Test func createNoteNeedsTheCreateFlag() async throws {
        try await allow(AgentPermissions(writableFolders: ["Notes"], allowCreate: false))

        let answer = await call("create_note", ["folder": "Notes", "title": "Plan"])

        #expect(answer.isError)
        #expect(answer.text.hasPrefix("Agents may not create notes."))
    }

    @Test func createNoteInAnAllowedSubFolder() async throws {
        try await allow(AgentPermissions(writableFolders: ["Work"]))

        try await create("Call notes", in: "Work/Clients")

        #expect(FileManager.default.fileExists(atPath: vault.path("Work/Clients/Call notes.md")))
    }

    @Test func createNoteMakesAMissingFolderWhereAgentsMayWrite() async throws {
        let answer = await call("create_note", ["folder": "notes/ABC-1/Details", "title": "Plan"])

        #expect(answer.isError == false, "\(answer.text)")
        #expect(try object(answer.text)["createdFolder"] as? String == "Notes/ABC-1/Details")
        #expect(FileManager.default.fileExists(atPath: vault.path("Notes/ABC-1/Details/Plan.md")))
    }

    @Test func createNoteDoesNotMakeAFolderWhereAgentsMayNotWrite() async throws {
        let answer = await call("create_note", ["folder": "Nowhere", "title": "Plan"])

        #expect(answer.isError)
        #expect(answer.text.hasPrefix("Agents may not change notes in Nowhere."))
        #expect(FileManager.default.fileExists(atPath: vault.path("Nowhere")) == false)
    }

    @Test func appendToNoteAtTheTopPutsTheNewestEntryFirst() async throws {
        let id = try await create("Changelog", body: "Intro\n\n## Changes\n\n- old\n")

        let answer = await call("append_to_note", ["id": .string(id), "text": "- new", "section": "Changes", "position": "top"])

        #expect(answer.isError == false, "\(answer.text)")
        #expect(try file("Notes/Changelog.md").hasSuffix("---\nIntro\n\n## Changes\n\n- new\n- old\n"))
    }

    @Test func readSectionGivesOneSectionAndTheHash() async throws {
        let id = try await create("Task", body: "## Status\n\nactive\n\n## Log\n\n- a\n")
        let hash = try object(await call("read_note", ["id": .string(id)]).text)["hash"] as? String

        let section = try object(await call("read_section", ["id": .string(id), "heading": "status"]).text)
        let missing = await call("read_section", ["id": .string(id), "heading": "Plan"])

        #expect(section["text"] as? String == "active")
        #expect(section["hash"] as? String == hash)
        #expect(missing.isError)
        #expect(missing.text == "The note has no section Plan. Sections: ## Status, ## Log.")
    }

    @Test func updateSectionChangesOnlyThatSection() async throws {
        let id = try await create("Task", body: "## Status\n\nactive\n\n## Log\n\n- a\n")
        let hash = try #require(try object(await call("read_section", ["id": .string(id), "heading": "Status"]).text)["hash"] as? String)

        let answer = await call("update_section", ["id": .string(id), "heading": "Status", "text": "review", "expectedHash": .string(hash)])
        let stale = await call("update_section", ["id": .string(id), "heading": "Status", "text": "done", "expectedHash": .string(hash)])

        #expect(answer.isError == false, "\(answer.text)")
        #expect(try file("Notes/Task.md").hasSuffix("---\n## Status\n\nreview\n\n## Log\n\n- a\n"))
        #expect(stale.text == "The note changed since you read it, read it again.")
        #expect(try await ports.agentChanges.changes(after: .distantPast).map(\.tool).last == "update_section")
    }

    @Test func replaceInNoteChangesOneLine() async throws {
        let id = try await create("Plan", body: "- [ ] code\n- [ ] tests\n")

        let answer = await call("replace_in_note", ["id": .string(id), "old": "- [ ] tests", "new": "- [x] tests"])
        let twice = await call("replace_in_note", ["id": .string(id), "old": "- [", "new": "* ["])
        let missing = await call("replace_in_note", ["id": .string(id), "old": "- [ ] docs", "new": "x"])

        #expect(answer.isError == false, "\(answer.text)")
        #expect(try file("Notes/Plan.md").hasSuffix("---\n- [ ] code\n- [x] tests\n"))
        #expect(twice.text == "The note has this text 2 times. Add more of the text around it, so that it matches one place.")
        #expect(missing.isError)
    }

    @Test func replaceInANoteInAForbiddenFolderIsRefused() async throws {
        try await allow(AgentPermissions(writableFolders: ["Work"]))
        let id = try await create("Plan", in: "Work", body: "a")
        try await allow(AgentPermissions(writableFolders: ["Notes"]))

        let answer = await call("replace_in_note", ["id": .string(id), "old": "a", "new": "b"])

        #expect(answer.isError)
        #expect(try file("Work/Plan.md").hasSuffix("---\na\n"))
    }

    @Test func batchEditChangesSeveralNotesAndKeepsOneVersion() async throws {
        let plan = try await create("Plan", body: "## Status\n\nactive\n\n## Steps\n\n- [ ] a\n- [ ] b\n")
        let log = try await create("Changelog", body: "## Changes\n\n- old\n")
        let operations: Value = [
            ["tool": "replace_in_note", "id": .string(plan), "old": "- [ ] a", "new": "- [x] a"],
            ["tool": "update_section", "id": .string(plan), "heading": "Status", "text": "review"],
            ["tool": "append_to_note", "id": .string(log), "section": "Changes", "text": "- new", "position": "top"],
        ]

        let answer = await call("batch_edit", ["operations": operations])

        #expect(answer.isError == false, "\(answer.text)")
        #expect(try object(answer.text)["operations"] as? Int == 3)
        #expect(try file("Notes/Plan.md").hasSuffix("---\n## Status\n\nreview\n\n## Steps\n\n- [x] a\n- [ ] b\n"))
        #expect(try file("Notes/Changelog.md").hasSuffix("## Changes\n\n- new\n- old\n"))
        #expect(try await ports.agentChanges.changes(after: .distantPast).map(\.tool).suffix(2) == ["batch_edit", "batch_edit"])
    }

    @Test func batchEditWritesNothingWhenOneOperationFails() async throws {
        let plan = try await create("Plan", body: "- [ ] a\n")
        let before = try file("Notes/Plan.md")
        let operations: Value = [
            ["tool": "replace_in_note", "id": .string(plan), "old": "- [ ] a", "new": "- [x] a"],
            ["tool": "replace_in_note", "id": .string(plan), "old": "- [ ] z", "new": "x"],
        ]

        let answer = await call("batch_edit", ["operations": operations])
        let wrongTool = await call("batch_edit", ["operations": [["tool": "trash_note", "id": .string(plan)]]])

        #expect(answer.isError)
        #expect(answer.text.hasPrefix("Operation 2: The note does not have this text."))
        #expect(answer.text.hasSuffix("Nothing was written."))
        #expect(try file("Notes/Plan.md") == before)
        #expect(wrongTool.text.hasPrefix("Operation 1: batch_edit takes replace_in_note"))
    }

    @Test func batchEditTakesTheOperationsAsAJSONString() async throws {
        let plan = try await create("Plan", body: "- [ ] a\n")

        let answer = await call("batch_edit", ["operations": .string("[{\"tool\": \"replace_in_note\", \"id\": \"\(plan)\", \"old\": \"[ ]\", \"new\": \"[x]\"}]")])

        #expect(answer.isError == false, "\(answer.text)")
        #expect(try file("Notes/Plan.md").hasSuffix("---\n- [x] a\n"))
    }

    @Test func listNotesGivesHeadingsWhenAsked() async throws {
        try await create("Details A", body: "Same start\n\n## Login\n")
        try await create("Details B", body: "Same start\n\n## Payments\n")

        let plain = try array(await call("list_notes").text)
        let detailed = try array(await call("list_notes", ["headings": true]).text)

        #expect(plain.allSatisfy { $0["headings"] == nil })
        #expect(detailed.compactMap { $0["headings"] as? [String] } == [["## Payments"], ["## Login"]])
    }

    @Test func listBacklinksFindsTheNotesThatLinkHere() async throws {
        let id = try await create("Changelog", body: "text")
        try await create("Release", body: "See [[Changelog]].")
        try await create("Other", body: "nothing")

        let links = try array(await call("list_backlinks", ["id": .string(id)]).text)

        #expect(links.map { $0["title"] as? String } == ["Release"])
    }

    @Test func appendToNoteAddsUnderTheSection() async throws {
        let id = try await create("Groceries", body: "## To buy\n\n- Milk")

        let answer = await call("append_to_note", ["id": .string(id), "text": "- Eggs", "section": "To buy"])

        #expect(answer.isError == false, "\(answer.text)")
        #expect(try file("Notes/Groceries.md").hasSuffix("## To buy\n\n- Milk\n- Eggs\n"))
    }

    @Test func appendToANoteInAForbiddenFolderIsRefused() async throws {
        try await allow(AgentPermissions(writableFolders: ["Work"]))
        let id = try await create("Plan", in: "Work")
        try await allow(AgentPermissions(writableFolders: ["Notes"]))
        let before = try file("Work/Plan.md")

        let answer = await call("append_to_note", ["id": .string(id), "text": "more"])

        #expect(answer.isError)
        #expect(try file("Work/Plan.md") == before)
    }

    @Test func readNoteByIdOrPathReturnsTheFileAndItsHash() async throws {
        let id = try await create("Groceries", body: "Milk")

        let byID = try object(await call("read_note", ["id": .string(id)]).text)
        let byPath = try object(await call("read_note", ["path": "Notes/Groceries.md"]).text)

        #expect(byID["text"] as? String == (try file("Notes/Groceries.md")))
        #expect(byID["hash"] as? String == ContentHash.of(Data(try file("Notes/Groceries.md").utf8)).rawValue)
        #expect(byPath["id"] as? String == id)
    }

    @Test func readNoteRefusesPathsOutsideTheNotes() async throws {
        let answer = await call("read_note", ["path": "../outside.md"])
        let config = await call("read_note", ["path": ".slate/agents.json"])

        #expect(answer.isError)
        #expect(answer.text.contains("is not a note in the notes folder"))
        #expect(config.isError)
    }

    @Test func updateNoteReplacesTheBodyAndKeepsTheHeader() async throws {
        let id = try await create("Groceries", body: "Milk")
        let read = try object(await call("read_note", ["id": .string(id)]).text)

        let answer = await call("update_note", ["id": .string(id), "body": "Bread\n", "expectedHash": .string(read["hash"] as? String ?? "")])

        #expect(answer.isError == false, "\(answer.text)")
        let text = try file("Notes/Groceries.md")
        #expect(text.contains("id: \(id)"))
        #expect(text.hasSuffix("---\nBread\n"))
    }

    @Test func updateNoteWithTheWholeFileKeepsOneHeader() async throws {
        let id = try await create("Groceries", body: "Milk")
        let read = try object(await call("read_note", ["id": .string(id)]).text)
        let whole = (read["text"] as? String ?? "").replacingOccurrences(of: "Milk", with: "Bread")

        _ = await call("update_note", ["id": .string(id), "body": .string(whole), "expectedHash": .string(read["hash"] as? String ?? "")])

        let text = try file("Notes/Groceries.md")
        #expect(text.components(separatedBy: "id: ").count == 2)
        #expect(text.hasSuffix("---\nBread\n"))
    }

    @Test func updateNoteWithAStaleHashIsRefused() async throws {
        let id = try await create("Groceries", body: "Milk")
        let read = try object(await call("read_note", ["id": .string(id)]).text)
        _ = await call("append_to_note", ["id": .string(id), "text": "Eggs"])
        let before = try file("Notes/Groceries.md")

        let answer = await call("update_note", ["id": .string(id), "body": "Bread", "expectedHash": .string(read["hash"] as? String ?? "")])

        #expect(answer.isError)
        #expect(answer.text == "The note changed since you read it, read it again.")
        #expect(try file("Notes/Groceries.md") == before)
    }

    @Test func moveNoteNeedsBothFoldersAllowed() async throws {
        let id = try await create("Groceries")

        let refused = await call("move_note", ["id": .string(id), "folder": "Work"])
        try await allow(AgentPermissions(writableFolders: ["Notes", "Work"]))
        let moved = await call("move_note", ["id": .string(id), "folder": "Work/Clients"])

        #expect(refused.isError)
        #expect(moved.isError == false, "\(moved.text)")
        #expect(FileManager.default.fileExists(atPath: vault.path("Work/Clients/Groceries.md")))
        #expect(FileManager.default.fileExists(atPath: vault.path("Notes/Groceries.md")) == false)
    }

    @Test func moveNoteMakesAMissingFolderAndRemovesTheEmptyOne() async throws {
        let id = try await create("Groceries", in: "Notes/Old")

        let moved = await call("move_note", ["id": .string(id), "folder": "Notes/New/Shop"])

        #expect(moved.isError == false, "\(moved.text)")
        let answer = try object(moved.text)
        #expect(answer["createdFolder"] as? String == "Notes/New/Shop")
        #expect(answer["removedFolder"] as? String == "Notes/Old")
        #expect(FileManager.default.fileExists(atPath: vault.path("Notes/New/Shop/Groceries.md")))
        #expect(FileManager.default.fileExists(atPath: vault.path("Notes/Old")) == false)
    }

    @Test func moveNoteKeepsAFolderThatStillHasFiles() async throws {
        let id = try await create("Groceries", in: "Notes/Old")
        try await create("Recipes", in: "Notes/Old")

        let moved = try object(await call("move_note", ["id": .string(id), "folder": "Notes"]).text)

        #expect(moved["removedFolder"] == nil)
        #expect(FileManager.default.fileExists(atPath: vault.path("Notes/Old/Recipes.md")))
    }

    @Test func trashNoteIsOffByDefault() async throws {
        let id = try await create("Groceries")

        let refused = await call("trash_note", ["id": .string(id)])
        try await allow(AgentPermissions(writableFolders: ["Notes"], allowTrash: true))
        let trashed = await call("trash_note", ["id": .string(id)])

        #expect(refused.text.hasPrefix("Agents may not move notes to the Trash."))
        #expect(trashed.isError == false, "\(trashed.text)")
        #expect(FileManager.default.fileExists(atPath: vault.path("Notes/Groceries.md")) == false)
        #expect(try await ports.trash.items().map(\.originalPath.rawValue) == ["Notes/Groceries.md"])
    }

    @Test func attachImageCopiesTheImageAndAppendsTheBlock() async throws {
        let id = try await create("Groceries", body: "Milk")

        let answer = await call("attach_image", ["id": .string(id), "base64": .string(Self.png.base64EncodedString()), "caption": "The shelf"])

        #expect(answer.isError == false, "\(answer.text)")
        let names = try FileManager.default.contentsOfDirectory(atPath: vault.path("_attachments"))
        #expect(names.count == 1)
        #expect(names.first?.hasSuffix("-agent.png") == true)
        #expect(try Data(contentsOf: vault.url.appendingPathComponent("_attachments/\(names[0])")) == Self.png)
        #expect(try file("Notes/Groceries.md").hasSuffix("Milk\n\n![The shelf](../_attachments/\(names[0]))\n"))
        #expect(try object(answer.text)["placedAt"] as? String == "the end of the note")
    }

    @Test func attachImageUnderASection() async throws {
        let id = try await create("Bug", body: "## Screens\n\n## Log\n\n- a\n")

        let answer = await call("attach_image", ["id": .string(id), "base64": .string(Self.png.base64EncodedString()), "section": "Screens"])

        #expect(try object(answer.text)["placedAt"] as? String == "the end of the section Screens")
        #expect(try file("Notes/Bug.md").contains("## Screens\n\n![](../_attachments/"))
    }

    @Test func attachImageUnderAListItemKeepsTheList() async throws {
        let id = try await create("Steps", body: "1. Open the app\n2. Tap Delete\n")

        let answer = await call("attach_image", ["id": .string(id), "base64": .string(Self.png.base64EncodedString()), "after": "Open the app"])

        #expect(try object(answer.text)["placedAt"] as? String == "under the line with Open the app")
        let names = try FileManager.default.contentsOfDirectory(atPath: vault.path("_attachments"))
        #expect(try file("Notes/Steps.md").hasSuffix("1. Open the app\n\n   ![](../_attachments/\(names[0]))\n\n2. Tap Delete\n"))
    }

    @Test func attachImageAfterMissingTextWritesNothing() async throws {
        let id = try await create("Steps", body: "1. Open the app\n")

        let answer = await call("attach_image", ["id": .string(id), "base64": .string(Self.png.base64EncodedString()), "after": "Close"])

        #expect(answer.isError)
        let names = (try? FileManager.default.contentsOfDirectory(atPath: vault.path("_attachments"))) ?? []
        #expect(names.isEmpty)
    }

    @Test func attachImageFromAPathAndRefusesOtherFiles() async throws {
        let id = try await create("Groceries")
        let image = support.url.appendingPathComponent("photo.png")
        try Self.png.write(to: image)
        let text = try support.write("not an image at all", to: "notes.txt")

        let fromPath = await call("attach_image", ["id": .string(id), "path": .string(image.path)])
        let refused = await call("attach_image", ["id": .string(id), "path": .string(text.path)])

        #expect(fromPath.isError == false, "\(fromPath.text)")
        #expect(refused.text == "attach_image takes PNG, JPEG, GIF, HEIC or WebP images only.")
    }

    @Test func listAndSearchFindTheNotes() async throws {
        try await create("Groceries", body: "Milk and bread")
        try await allow(AgentPermissions(writableFolders: ["Notes", "Work"]))
        try await create("Client call", in: "Work/Clients", body: "Bread for the team")

        let all = try array(await call("list_notes").text)
        let work = try array(await call("list_notes", ["folder": "Work"]).text)
        let found = try array(await call("search_notes", ["query": "bread", "folder": "Notes"]).text)

        #expect(Set(all.compactMap { $0["title"] as? String }) == ["Groceries", "Client call"])
        #expect(work.compactMap { $0["path"] as? String } == ["Work/Clients/Client call.md"])
        #expect(found.compactMap { $0["title"] as? String } == ["Groceries"])
        #expect(found.first?["snippet"] != nil)
    }

    @Test func openInSlateUsesTheURLScheme() async throws {
        let id = try await create("Groceries")

        let answer = await call("open_in_slate", ["id": .string(id)])

        #expect(answer.text == "Slate shows Groceries.")
        #expect(opened.urls.map(\.absoluteString) == ["slate://open?id=\(id)"])
    }

    @Test func theNoteResourceGivesTheText() async throws {
        let id = try await create("Groceries", body: "Milk")

        let resources = try await runner.resources()
        let text = try await runner.readResource(MCPToolRunner.uri(for: NoteID(rawValue: id)))

        #expect(resources.map(\.uri) == ["slate://note/\(id)"])
        #expect(text == (try file("Notes/Groceries.md")))
    }

    @Test func missingArgumentsAndUnknownToolsAnswerWithASentence() async throws {
        #expect(await call("append_to_note", ["id": "x"]).text == "Missing: text. append_to_note takes id, text, position, section; required: id, text. Nothing was changed. Call it again with these names.")
        #expect(await call("append_to_note", ["id": "x", "text": "y"]).text.hasPrefix("No note matches x."))
        #expect(await call("delete_everything").text.hasPrefix("Slate has no tool delete_everything."))
    }

    @Test func createNoteRefusesAnUnknownArgumentAndWritesNothing() async throws {
        let answer = await call("create_note", ["folder": "Notes", "title": "Analysis", "text": "The whole analysis"])

        #expect(answer.isError)
        #expect(answer.text.hasPrefix("create_note has no argument text. create_note takes folder, title, body; required: folder, title."))
        #expect(FileManager.default.fileExists(atPath: vault.url.appendingPathComponent("Notes/Analysis.md").path) == false)
    }

    @Test func createNoteSaysHowManyLinesItWroteAndWarnsAboutAnEmptyNote() async throws {
        let full = try object(await call("create_note", ["folder": "Notes", "title": "Plan", "body": "One\nTwo\n"]).text)
        let empty = try object(await call("create_note", ["folder": "Notes", "title": "Empty"]).text)

        #expect(full["lines"] as? Int == 2)
        #expect(full["warning"] == nil)
        #expect(empty["lines"] as? Int == 0)
        #expect(empty["warning"] as? String == "The note has no text. Add it with update_note and the argument body.")
    }

    @Test func updateNoteNamesEveryMissingArgumentAtOnce() async throws {
        let id = try await create("Groceries", body: "Milk")

        let answer = await call("update_note", ["id": .string(id), "text": "Bread"])
        let written = await call("update_note", ["id": .string(id), "body": "Bread\nEggs", "expectedHash": .string(try object(await call("read_note", ["id": .string(id)]).text)["hash"] as? String ?? "")])

        #expect(answer.text.hasPrefix("update_note has no argument text. Missing: body, expectedHash."))
        #expect(try object(written.text)["lines"] as? Int == 2)
    }

    @Test func aValueOfTheWrongTypeIsRefused() async throws {
        let answer = await call("list_notes", ["limit": "many", "headings": "yes"])

        #expect(answer.isError)
        #expect(answer.text.hasPrefix("Wrong type: headings (true or false), limit (a number)."))
    }

    @Test func batchEditRefusesAnUnknownArgumentInAnOperation() async throws {
        let log = try await create("Changelog", body: "## Changes\n\n- old\n")
        let before = try file("Notes/Changelog.md")

        let answer = await call("batch_edit", ["operations": [["tool": "append_to_note", "id": .string(log), "heading": "Changes", "text": "- new"]]])

        #expect(answer.text.hasPrefix("Operation 1: append_to_note has no argument heading."))
        #expect(try file("Notes/Changelog.md") == before)
    }

    @Test func everyToolRefusesUnknownArgumentsInItsSchema() {
        for tool in MCPToolCatalog.tools {
            let schema = tool.inputSchema.objectValue ?? [:]
            let properties = Set((schema["properties"]?.objectValue ?? [:]).keys)
            let required = (schema["required"]?.arrayValue ?? []).compactMap(\.stringValue)
            #expect(schema["additionalProperties"] == false, "\(tool.name)")
            #expect(required.allSatisfy(properties.contains), "\(tool.name)")
        }
    }

    @Test func anOldServerRefusesEveryCallAfterAnInstall() async throws {
        let tool = vault.url.appendingPathComponent(".slate/slate")
        try Data("old".utf8).write(to: tool)
        var old = runner
        old.executable = ExecutableStamp(path: tool.path)
        try Data("new".utf8).write(to: vault.url.appendingPathComponent(".slate/slate.new"))
        _ = try FileManager.default.replaceItemAt(tool, withItemAt: vault.url.appendingPathComponent(".slate/slate.new"))

        let answer = await old.call("create_note", arguments: ["folder": "Notes", "title": "Plan", "body": "One"])

        #expect(answer.isError == true)
        #expect(FileManager.default.fileExists(atPath: vault.url.appendingPathComponent("Notes/Plan.md").path) == false)
        #expect(await call("list_folders").isError == false)
    }

    @Test func aNoteCanBeNamedByPathLinkOrTitle() async throws {
        let id = try await create("Groceries")
        let absolute = vault.url.appendingPathComponent("Notes/Groceries.md").path

        for reference in ["Notes/Groceries.md", absolute, "slate://note/\(id)", "slate://open?id=\(id)", "groceries"] {
            let answer = await call("append_to_note", ["id": .string(reference), "text": .string("- \(reference.count)")])
            #expect(answer.isError == false, "\(reference): \(answer.text)")
        }

        let text = try file("Notes/Groceries.md")
        #expect(text.components(separatedBy: "\n- ").count == 6)
    }

    @Test func anUnknownOrSharedTitleIsNotFound() async throws {
        try await create("Plan")
        try "---\ntitle: Plan\n---\nOther\n".write(to: vault.url.appendingPathComponent("Notes/Plan copy.md"), atomically: true, encoding: .utf8)

        let shared = await call("append_to_note", ["id": .string("Plan"), "text": .string("x")])
        let unknown = await call("append_to_note", ["id": .string("Nothing"), "text": .string("x")])

        #expect(shared.isError)
        #expect(unknown.isError)
    }

    @Test func aTrashedNoteIsListedAndComesBack() async throws {
        try await allow(AgentPermissions(writableFolders: ["Notes"], allowTrash: true))
        let id = try await create("Groceries")
        #expect(await call("trash_note", ["id": .string(id)]).isError == false)

        let listed = try array(await call("list_trash").text)
        let restored = await call("restore_note", ["path": "Notes/Groceries.md"])

        #expect(listed.map { $0["path"] as? String } == ["Notes/Groceries.md"])
        #expect(restored.isError == false, "\(restored.text)")
        #expect(try object(restored.text)["id"] as? String == id)
        #expect(FileManager.default.fileExists(atPath: vault.url.appendingPathComponent("Notes/Groceries.md").path))
        #expect(await call("restore_note", ["path": "Notes/Other.md"]).isError)
    }

    @Test func questionsAreListedAndAnswered() async throws {
        let id = try await create("Plan", in: "Notes/Task", body: "> [!QUESTION]\n> Which cache?\n\n> [!QUESTION] Owner\n> Who owns it?")
        try await create("Other", in: "Notes", body: "> [!QUESTION]\n> Not in the task.")

        let listed = try array(await call("list_questions", ["folder": "Notes/Task"]).text)
        let answered = await call("answer_question", ["id": .string(id), "number": 2, "answer": "The platform team."])
        let after = try array(await call("list_questions", ["id": .string(id)]).text)

        #expect(listed.map { $0["question"] as? String } == ["Which cache?", "Who owns it?"])
        #expect(listed.last?["title"] as? String == "Owner")
        #expect(answered.isError == false, "\(answered.text)")
        #expect(try object(answered.text)["open"] as? Int == 1)
        #expect(after.map { $0["number"] as? Int } == [1])
        #expect(try file("Notes/Task/Plan.md").contains("> [!ANSWER] Owner\n> Who owns it?\n>\n> **Answer:** The platform team."))
        #expect(await call("answer_question", ["id": .string(id), "number": 5, "answer": "x"]).isError)
        #expect(await call("list_questions").isError)
    }

    @Test func aFolderMovesAndRenames() async throws {
        try await create("Plan", in: "Notes/Old")

        let moved = await call("move_folder", ["folder": "Notes/Old", "to": "Notes/Archive/Old"])
        let renamed = await call("move_folder", ["folder": "Notes/Archive/Old", "to": "Notes/Archive/Older"])

        #expect(moved.isError == false, "\(moved.text)")
        #expect(renamed.isError == false, "\(renamed.text)")
        #expect(try object(renamed.text)["folder"] as? String == "Notes/Archive/Older")
        #expect(FileManager.default.fileExists(atPath: vault.url.appendingPathComponent("Notes/Archive/Older/Plan.md").path))
    }

    @Test func aFolderOutsideTheAllowedOnesStays() async throws {
        try await create("Plan", in: "Notes/Old")

        let answer = await call("move_folder", ["folder": "Notes/Old", "to": "Work/Old"])

        #expect(answer.isError)
        #expect(FileManager.default.fileExists(atPath: vault.url.appendingPathComponent("Notes/Old/Plan.md").path))
    }

    @Test func aTopLevelFolderMovesIntoAnAllowedFolder() async throws {
        try await allow(AgentPermissions(writableFolders: ["Notes", "Work"]))

        let answer = await call("move_folder", ["folder": "Work", "to": "Notes/Work"])

        #expect(answer.isError == false, "\(answer.text)")
        #expect(try object(answer.text)["folder"] as? String == "Notes/Work")
        #expect(FileManager.default.fileExists(atPath: vault.path("Notes/Work/Clients")))
        #expect(try await ports.config.spaces().space(SpaceName(rawValue: "Work")) == nil)
    }

    @Test func aFolderMovesToTheTopLevel() async throws {
        try await allow(AgentPermissions(writableFolders: ["Notes", "Old"]))
        try await create("Plan", in: "Notes/Old")

        let answer = await call("move_folder", ["folder": "Notes/Old", "to": "Old"])

        #expect(answer.isError == false, "\(answer.text)")
        #expect(FileManager.default.fileExists(atPath: vault.path("Old/Plan.md")))
    }

    @Test func createFolderMakesItWhereAgentsMayWrite() async throws {
        let made = await call("create_folder", ["folder": "notes/Archive/2026"])
        let refused = await call("create_folder", ["folder": "Work/Archive"])
        let twice = await call("create_folder", ["folder": "Notes/Archive"])

        #expect(made.isError == false, "\(made.text)")
        #expect(try object(made.text)["folder"] as? String == "Notes/Archive/2026")
        #expect(FileManager.default.fileExists(atPath: vault.path("Notes/Archive/2026")))
        #expect(refused.isError)
        #expect(refused.text.hasPrefix("Agents may not change notes in Work/Archive."))
        #expect(FileManager.default.fileExists(atPath: vault.path("Work/Archive")) == false)
        #expect(twice.isError)
        #expect(try await ports.agentChanges.changes(after: .distantPast).map(\.tool) == ["create_folder"])
    }

    @Test func deleteFolderNeedsTheTrashAndGivesTheNotesToTheParent() async throws {
        try await create("Plan", in: "Notes/Old")

        let refused = await call("delete_folder", ["folder": "Notes/Old"])
        try await allow(AgentPermissions(writableFolders: ["Notes"], allowTrash: true))
        let deleted = await call("delete_folder", ["folder": "Notes/Old"])

        #expect(refused.isError)
        #expect(refused.text.hasPrefix("Agents may not move notes to the Trash."))
        #expect(deleted.isError == false, "\(deleted.text)")
        #expect(FileManager.default.fileExists(atPath: vault.path("Notes/Plan.md")))
        #expect(FileManager.default.fileExists(atPath: vault.path("Notes/Old")) == false)
    }

    @Test func setFolderLookChangesOnlyAnAllowedTopLevelFolder() async throws {
        let set = await call("set_folder_look", ["folder": "Notes", "color": "Green", "icon": "Star"])
        let sub = await call("set_folder_look", ["folder": "Work/Clients", "color": "red"])
        let forbidden = await call("set_folder_look", ["folder": "Work", "color": "red"])
        let unknown = await call("set_folder_look", ["folder": "Notes", "color": "gold"])

        #expect(set.isError == false, "\(set.text)")
        let notes = try await ports.config.spaces().space(SpaceName(rawValue: "Notes"))
        #expect(notes?.color == .green)
        #expect(notes?.icon == "star.fill")
        #expect(sub.isError)
        #expect(sub.text.hasPrefix("Only top-level folders"))
        #expect(forbidden.isError)
        #expect(unknown.isError)
        #expect(unknown.text.hasPrefix("gold is not a colour of Slate."))
        #expect(try await ports.config.spaces().space(SpaceName(rawValue: "Work"))?.color == .blue)
    }
}
