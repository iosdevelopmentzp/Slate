import Foundation
import Testing
@testable import SlateData

@Suite struct ClaudeAssistantTests {
    @Test func theSearchPathPutsTheClaudeFoldersFirst() {
        #expect(ClaudeAssistant.searchPath(home: "/Users/me", current: "/usr/bin:/bin") == "/Users/me/.local/bin:/Users/me/.claude/local:/opt/homebrew/bin:/usr/local/bin:/usr/bin:/bin")
        #expect(ClaudeAssistant.searchPath(home: "/Users/me", current: nil).hasSuffix(":/usr/bin:/bin:/usr/sbin:/sbin"))
    }

    @Test func claudeRunsWithoutToolsAndWithoutMCPServers() {
        #expect(ClaudeAssistant.arguments == ["--output-format", "text", "--no-session-persistence", "--tools", "", "--strict-mcp-config"])
    }
}
