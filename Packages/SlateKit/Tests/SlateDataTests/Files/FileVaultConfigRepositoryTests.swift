import Foundation
import SlateDomain
import SlateTestSupport
import Testing
@testable import SlateData

@Suite struct FileVaultConfigRepositoryTests {
    private let folder: TemporaryDirectory
    private let repository: FileVaultConfigRepository

    init() throws {
        folder = try TemporaryDirectory()
        repository = FileVaultConfigRepository(root: folder.url)
    }

    private func makeFolders(_ names: [String]) throws {
        for name in names {
            try FileManager.default.createDirectory(at: folder.url.appendingPathComponent(name), withIntermediateDirectories: true)
        }
    }

    @Test func assistantPromptsComeFromTheMarkdownFilesOfThePromptsFolder() async throws {
        #expect(try await repository.assistantPrompts() == [])
        try makeFolders([".slate/prompts"])
        let prompts = folder.url.appendingPathComponent(".slate/prompts")
        try Data("Write release notes.".utf8).write(to: prompts.appendingPathComponent("Release notes.md"))
        try Data("Find risks.".utf8).write(to: prompts.appendingPathComponent("10 Risks.md"))
        try Data("x".utf8).write(to: prompts.appendingPathComponent("notes.txt"))
        try Data(" ".utf8).write(to: prompts.appendingPathComponent("Empty.md"))

        let found = try await repository.assistantPrompts()

        #expect(found.map(\.title) == ["10 Risks", "Release notes"])
        #expect(found.map(\.instruction) == ["Find risks.", "Write release notes."])
    }

    @Test func agentPermissionsDefaultWithoutAFileAndRoundTrip() async throws {
        #expect(try await repository.agentPermissions() == AgentPermissions())

        let permissions = AgentPermissions(writableFolders: ["AI", "Work/Clients"], allowCreate: false, allowTrash: true)
        try await repository.saveAgentPermissions(permissions)

        #expect(try await repository.agentPermissions() == permissions)
        let text = try String(contentsOf: folder.url.appendingPathComponent(".slate/agents.json"), encoding: .utf8)
        #expect(text.contains("\"writableFolders\" : [\n    \"AI\",\n    \"Work/Clients\"\n  ]"))
    }

    @Test func unknownKeysInAgentsJSONSurviveASave() async throws {
        _ = try folder.write(#"{"version":1,"note":"mine","allowTrash":true}"#, to: ".slate/agents.json")

        #expect(try await repository.agentPermissions().allowTrash)
        try await repository.saveAgentPermissions(AgentPermissions(writableFolders: ["AI"]))

        let text = try String(contentsOf: folder.url.appendingPathComponent(".slate/agents.json"), encoding: .utf8)
        #expect(text.contains(#""note" : "mine""#))
    }

    @Test func withoutAFileTheFoldersOnDiskAreListedAndQuickNotesGoToNotes() async throws {
        try makeFolders(["Work", "Notes", "Ideas", "_attachments", ".slate"])

        let config = try await repository.spaces()

        #expect(config.spaces.map(\.folder.rawValue) == ["Ideas", "Notes", "Work"])
        #expect(config.spaces.first?.icon == "folder.fill")
        #expect(config.captureSpace == SpaceName(rawValue: "Notes"))
    }

    @Test func aConfigWithoutCaptureSpaceKeepsQuickNotesInNotes() async throws {
        try makeFolders(["Notes", "Work"])
        _ = try folder.write(#"{"version": 1, "spaces": [{"folder": "Notes"}, {"folder": "Work"}]}"#, to: ".slate/spaces.json")

        let config = try await repository.spaces()

        #expect(config.captureSpace == SpaceName(rawValue: "Notes"))
        #expect(config.archiveSpace == SpaceName(rawValue: "Notes"))
    }

    @Test func savedOrderAndIconsAreReadBackAndUnknownKeysSurvive() async throws {
        try makeFolders(["Inbox", "Tasks"])
        _ = try folder.write(#"{"version": 1, "theme": "x", "spaces": [{"folder": "Tasks", "icon": "star", "color": "red"}, {"folder": "Inbox"}]}"#, to: ".slate/spaces.json")

        var config = try await repository.spaces()
        #expect(config.spaces.map(\.folder.rawValue) == ["Tasks", "Inbox"])
        #expect(config.spaces.first?.icon == "star")
        #expect(config.spaces.map(\.color) == [.red, .blue])

        config.spaces[0].icon = "bolt"
        config.spaces[1].color = .teal
        try await repository.saveSpaces(config)

        let text = try String(contentsOf: folder.url.appendingPathComponent(".slate/spaces.json"), encoding: .utf8)
        #expect(text.contains(#""theme" : "x""#))
        #expect(text.contains(#""color" : "red""#))
        #expect(text.contains(#""color" : "teal""#))
        #expect(try await repository.spaces().spaces.first?.icon == "bolt")
    }

    @Test func projectIsReadBackAndItsUnknownKeysSurvive() async throws {
        try makeFolders(["Notes", "MyApp"])
        _ = try folder.write(#"{"version": 1, "spaces": [{"folder": "Notes"}, {"folder": "MyApp", "project": {"id": "p1", "repositories": ["/tmp/myapp"], "board": "x"}}]}"#, to: ".slate/spaces.json")

        var config = try await repository.spaces()
        #expect(config.spaces.first?.project == nil)
        #expect(config.spaces.last?.project == ProjectInfo(id: "p1", repositories: ["/tmp/myapp"]))

        config.spaces[1].project?.remote = "git@gitlab.example.com:group/myapp.git"
        config.spaces[0].project = ProjectInfo(id: "p2")
        try await repository.saveSpaces(config)

        let text = try String(contentsOf: folder.url.appendingPathComponent(".slate/spaces.json"), encoding: .utf8)
        #expect(text.contains(#""board" : "x""#))
        let saved = try await repository.spaces().spaces
        #expect(saved.map(\.project?.id) == ["p2", "p1"])
        #expect(saved.last?.project?.remote == "git@gitlab.example.com:group/myapp.git")
    }

    @Test func folderMissingOnDiskIsDropped() async throws {
        try makeFolders(["Inbox"])
        _ = try folder.write(#"{"version": 1, "spaces": [{"folder": "Gone"}, {"folder": "Inbox"}]}"#, to: ".slate/spaces.json")

        #expect(try await repository.spaces().spaces.map(\.folder.rawValue) == ["Inbox"])
    }

    @Test func userTypeFilesExtendTheBuiltIns() async throws {
        _ = try folder.write(#"{"version": 1, "type": "bug", "title": "Bug", "icon": "ant", "defaultSpace": "Tasks", "fields": ["ticket"]}"#, to: ".slate/types/bug.json")
        _ = try folder.write(#"{"version": 1, "type": "task", "title": "Job", "icon": "briefcase"}"#, to: ".slate/types/task.json")

        let types = try await repository.types()

        #expect(types.map(\.name) == ["note", "task", "daily", "snippet", "meeting", "bug"])
        #expect(types.first { $0.name == "task" }?.title == "Job")
        #expect(types.last?.defaultSpace == SpaceName(rawValue: "Tasks"))
    }

    @Test func ensureDefaultsWritesTheFolderListWithoutAFile() async throws {
        try makeFolders(["Inbox"])
        _ = try folder.write(#"{"version": 1, "writableFolders": ["Inbox"]}"#, to: ".slate/agents.json")

        try await repository.ensureDefaults()

        let written = Set(try FileManager.default.contentsOfDirectory(atPath: folder.path(".slate")))
        #expect(written == ["spaces.json", "agents.json"])
        #expect(try await repository.spaces().spaces.map(\.folder.rawValue) == ["Drafts", "Inbox"])
    }

    @Test func migrationAddsDraftsWhenQuickNotesGoToNotes() async throws {
        try makeFolders(["Notes", "Work"])
        _ = try folder.write(#"{"version": 1, "spaces": [{"folder": "Notes"}, {"folder": "Work"}], "captureSpace": "Notes", "archiveSpace": "Notes"}"#, to: ".slate/spaces.json")

        try await repository.ensureDefaults()

        let config = try await repository.spaces()
        #expect(FileManager.default.fileExists(atPath: folder.path("Drafts")))
        #expect(config.spaces.map(\.folder.rawValue) == ["Drafts", "Notes", "Work"])
        #expect(config.spaces.first?.icon == "square.and.pencil")
        #expect(config.captureSpace == SpaceName(rawValue: "Drafts"))
        #expect(config.archiveSpace == SpaceName(rawValue: "Drafts"))
        #expect(try await repository.agentPermissions().writableFolders == ["Notes"])
        let text = try String(contentsOf: folder.url.appendingPathComponent(".slate/spaces.json"), encoding: .utf8)
        #expect(text.contains(#""version" : 2"#))
    }

    @Test func migrationChangesNothingWhenQuickNotesGoToInbox() async throws {
        try makeFolders(["Inbox", "Notes"])
        _ = try folder.write(#"{"version": 1, "spaces": [{"folder": "Inbox"}, {"folder": "Notes"}], "captureSpace": "Inbox", "archiveSpace": "Notes"}"#, to: ".slate/spaces.json")

        try await repository.ensureDefaults()

        let config = try await repository.spaces()
        #expect(FileManager.default.fileExists(atPath: folder.path("Drafts")) == false)
        #expect(config.spaces.map(\.folder.rawValue) == ["Inbox", "Notes"])
        #expect(config.captureSpace == SpaceName(rawValue: "Inbox"))
        #expect(config.archiveSpace == SpaceName(rawValue: "Notes"))
        #expect(FileManager.default.fileExists(atPath: folder.path(".slate/agents.json")) == false)
        let text = try String(contentsOf: folder.url.appendingPathComponent(".slate/spaces.json"), encoding: .utf8)
        #expect(text.contains(#""version" : 2"#))
    }

    @Test func migrationRunsOnlyOnce() async throws {
        try makeFolders(["Notes"])
        _ = try folder.write(#"{"version": 1, "spaces": [{"folder": "Notes"}], "captureSpace": "Notes"}"#, to: ".slate/spaces.json")
        try await repository.ensureDefaults()
        var config = try await repository.spaces()
        config.captureSpace = SpaceName(rawValue: "Notes")
        config.spaces.removeAll { $0.folder == SpaceName(rawValue: "Drafts") }
        try FileManager.default.removeItem(atPath: folder.path("Drafts"))
        try await repository.saveSpaces(config)

        try await repository.ensureDefaults()

        let again = try await repository.spaces()
        #expect(FileManager.default.fileExists(atPath: folder.path("Drafts")) == false)
        #expect(again.captureSpace == SpaceName(rawValue: "Notes"))
        let text = try String(contentsOf: folder.url.appendingPathComponent(".slate/spaces.json"), encoding: .utf8)
        #expect(text.contains(#""version" : 2"#))
    }

    @Test func withoutFilesViewsAndActionsAreTheBuiltInOnes() async throws {
        #expect(try await repository.views().map(\.id) == ["open-todos", "active-tasks", "this-week", "untagged", "conflicts"])
        #expect(try await repository.actions().isEmpty)
    }

    @Test func linkPatternsRoundTripAndKeepUnknownKeys() async throws {
        try makeFolders(["Inbox"])
        _ = try folder.write(#"{"version": 1, "patterns": [{"id": "jira", "regex": "x", "url": "u/$1", "label": "$1", "color": "blue"}]}"#, to: ".slate/links.json")

        try await repository.saveLinkPatterns([LinkPattern(id: "jira", regex: "y", url: "v/$1", label: "$1")])

        #expect(try await repository.linkPatterns() == [LinkPattern(id: "jira", regex: "y", url: "v/$1", label: "$1")])
        let text = try String(contentsOf: folder.url.appendingPathComponent(".slate/links.json"), encoding: .utf8)
        #expect(text.contains(#""color" : "blue""#))
    }
}
