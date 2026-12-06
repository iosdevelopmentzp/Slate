import Foundation
import SlateData
import SlateTestSupport
import Testing

@Suite(.tags(.integration)) struct InstallSkillsIntegrationTests {
    private let root: TemporaryDirectory
    private let shell = ShellRunner(recorder: SpyCommandRecorder())
    private let fileManager = FileManager.default

    init() throws {
        root = try TemporaryDirectory()
        _ = try root.write("Use slate mcp.\n", to: "source/slate-task/SKILL.md")
        _ = try root.write("Use slate docs.\n", to: "source/slate/SKILL.md")
        try fileManager.createDirectory(atPath: root.path("home/.claude"), withIntermediateDirectories: true)
        try fileManager.createDirectory(atPath: root.path("home/.copilot"), withIntermediateDirectories: true)
    }

    private static var script: String {
        URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent()
            .deletingLastPathComponent()
            .deletingLastPathComponent()
            .deletingLastPathComponent()
            .deletingLastPathComponent()
            .appendingPathComponent("Scripts/install-skills.sh")
            .path
    }

    private var store: String { root.path("store") }
    private var claudeLink: String { root.path("home/.claude/skills/slate-task") }
    private var copilotLink: String { root.path("home/.copilot/skills/slate-task") }
    private var claudeSlateLink: String { root.path("home/.claude/skills/slate") }
    private var copilotSlateLink: String { root.path("home/.copilot/skills/slate") }
    private let slateLines = ["Installed the skill slate for Claude Code.", "Installed the skill slate for Copilot."]

    private func install(source: String? = nil) async throws -> [String] {
        let result = try await shell.run(
            "/bin/zsh",
            [Self.script],
            cwd: root.url.path,
            environment: [
                "HOME": root.path("home"),
                "SLATE_SKILLS_SOURCE": source ?? root.path("source"),
                "SLATE_SKILLS_STORE": store,
                "SLATE_CLAUDE_SKILLS": root.path("home/.claude/skills"),
                "SLATE_COPILOT_SKILLS": root.path("home/.copilot/skills"),
            ]
        )
        #expect(result.exitCode == 0)
        #expect(result.stderr.isEmpty, "\(result.stderr)")
        return result.stdout.split(separator: "\n").map(String.init)
    }

    private func destination(_ path: String) -> String? {
        try? fileManager.destinationOfSymbolicLink(atPath: path)
    }

    private func text(_ path: String) -> String? {
        try? String(contentsOfFile: path, encoding: .utf8)
    }

    @Test func aFreshRunMakesTheStoreAndTheLinks() async throws {
        let lines = try await install()

        #expect(lines == slateLines + ["Installed the skill slate-task for Claude Code."])
        #expect(text(store + "/slate-task/SKILL.md") == "Use slate mcp.\n")
        #expect(destination(claudeLink) == store + "/slate-task")
        #expect(fileManager.fileExists(atPath: copilotLink) == false)
    }

    @Test func theSkillSlateGoesToBothAgents() async throws {
        _ = try await install()

        #expect(destination(claudeSlateLink) == store + "/slate")
        #expect(destination(copilotSlateLink) == store + "/slate")
        #expect(text(copilotSlateLink + "/SKILL.md") == "Use slate docs.\n")
    }

    @Test func withoutClaudeCodeOnlyCopilotGetsTheSkillSlate() async throws {
        try fileManager.removeItem(atPath: root.path("home/.claude"))

        let lines = try await install()

        #expect(lines == ["Installed the skill slate for Copilot."])
        #expect(destination(copilotSlateLink) == store + "/slate")
        #expect(fileManager.fileExists(atPath: copilotLink) == false)
    }

    @Test func theRepositoryHoldsTheSkillsTheScriptNames() {
        let skills = URL(fileURLWithPath: Self.script).deletingLastPathComponent().deletingLastPathComponent().appendingPathComponent("Skills")

        for name in ["slate", "slate-task"] {
            #expect(fileManager.fileExists(atPath: skills.appendingPathComponent("\(name)/SKILL.md").path), "\(name)")
        }
    }

    @Test func aSecondRunChangesNothingAndPrintsNothing() async throws {
        _ = try await install()

        let lines = try await install()

        #expect(lines.isEmpty)
        #expect(destination(claudeLink) == store + "/slate-task")
    }

    @Test func aChangedSkillReachesTheStore() async throws {
        _ = try await install()
        _ = try root.write("Use slate mcp and slate docs.\n", to: "source/slate-task/SKILL.md")

        let lines = try await install()

        #expect(lines.isEmpty)
        #expect(text(claudeLink + "/SKILL.md") == "Use slate mcp and slate docs.\n")
    }

    @Test func aRealFolderAtTheLinkPlaceStays() async throws {
        _ = try root.write("Mine.\n", to: "home/.claude/skills/slate-task/SKILL.md")

        let lines = try await install()

        #expect(lines == slateLines + ["Left \(claudeLink) alone: it was not made by Slate."])
        #expect(destination(claudeLink) == nil)
        #expect(text(claudeLink + "/SKILL.md") == "Mine.\n")
    }

    @Test func aLinkIntoASlateCheckoutIsReplaced() async throws {
        let checkout = root.path("checkout/Skills/slate-task")
        try fileManager.createDirectory(atPath: checkout, withIntermediateDirectories: true)
        try fileManager.createDirectory(atPath: root.path("home/.claude/skills"), withIntermediateDirectories: true)
        try fileManager.createSymbolicLink(atPath: claudeLink, withDestinationPath: checkout)

        let lines = try await install()

        #expect(lines == slateLines + ["The skill slate-task now comes from the installed Slate. It pointed at \(checkout)."])
        #expect(destination(claudeLink) == store + "/slate-task")
        #expect(fileManager.fileExists(atPath: checkout))
    }

    @Test func aLinkToAnotherPlaceStays() async throws {
        let other = root.path("elsewhere/slate-task")
        try fileManager.createDirectory(atPath: other, withIntermediateDirectories: true)
        try fileManager.createDirectory(atPath: root.path("home/.claude/skills"), withIntermediateDirectories: true)
        try fileManager.createSymbolicLink(atPath: claudeLink, withDestinationPath: other)

        let lines = try await install()

        #expect(lines == slateLines + ["Left \(claudeLink) alone: it is a link to \(other)."])
        #expect(destination(claudeLink) == other)
    }

    @Test func aMissingAgentFolderGetsNoLink() async throws {
        try fileManager.removeItem(atPath: root.path("home/.claude"))
        try fileManager.removeItem(atPath: root.path("home/.copilot"))

        let lines = try await install()

        #expect(lines.isEmpty)
        #expect(fileManager.fileExists(atPath: root.path("home/.claude")) == false)
        #expect(fileManager.fileExists(atPath: root.path("home/.copilot")) == false)
        #expect(text(store + "/slate-task/SKILL.md") == "Use slate mcp.\n")
    }

    @Test func aMissingSourcePrintsOneLineAndKeepsTheStore() async throws {
        _ = try await install()
        let missing = root.path("missing")

        let lines = try await install(source: missing)

        #expect(lines == ["Skipped the skills: \(missing) is not there."])
        #expect(text(store + "/slate-task/SKILL.md") == "Use slate mcp.\n")
        #expect(destination(claudeLink) == store + "/slate-task")
    }

    @Test func aSkillRemovedFromTheSourceLeavesTheStoreAndItsLinkStays() async throws {
        _ = try root.write("Old.\n", to: "source/old-skill/SKILL.md")
        _ = try await install()
        let oldLink = root.path("home/.claude/skills/old-skill")
        try fileManager.createSymbolicLink(atPath: oldLink, withDestinationPath: store + "/old-skill")
        try fileManager.removeItem(atPath: root.path("source/old-skill"))

        let lines = try await install()

        #expect(lines == ["The skill old-skill is no longer part of Slate. Left the link \(oldLink): remove it when you like."])
        #expect(fileManager.fileExists(atPath: store + "/old-skill") == false)
        #expect(destination(oldLink) == store + "/old-skill")
    }
}
