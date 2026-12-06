import Foundation
import MCP
import SlateDomain
import Testing
@testable import SlateCLI

@Suite struct AgentGuideTextTests {
    @Test func everyCommandInTheGuideParses() {
        #expect(CommandText.commands(in: AgentGuide.block).count > 20)
        #expect(CommandText.failures(in: AgentGuide.block).isEmpty, "\(CommandText.failures(in: AgentGuide.block))")
    }

    @Test func theGuideNamesEveryTool() {
        for tool in MCPToolCatalog.tools {
            #expect(AgentGuide.block.contains("`\(tool.name)`"), "\(tool.name)")
        }
    }

    @Test func theGuideNamesEveryCommandGroup() {
        for group in ["slate folder", "slate note", "slate file", "slate trash", "slate plan", "slate docs"] {
            #expect(AgentGuide.block.contains("`\(group) "), "\(group)")
        }
    }

    @Test func everyTopicTheGuideNamesExists() {
        for topic in CommandText.topics(in: AgentGuide.block) {
            #expect(throws: Never.self, "\(topic)") {
                _ = try SlateGuide.topic(topic)
            }
        }
    }
}
