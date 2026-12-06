import ArgumentParser
import Testing
@testable import SlateCLI

struct CommandGroupsTests {
    @Test func theCommandsAreTheSameAsBefore() {
        let names = SlateCommand.configuration.subcommands.map { $0._commandName }
        #expect(names == ["new", "open", "append", "today", "search", "list", "path", "project", "task", "folder", "note", "file", "trash", "plan", "docs", "mcp", "version"])
    }

    @Test func theToolsAreTheSumOfTheAreas() {
        let areas = MCPToolCatalog.coreTools + MCPToolCatalog.folderTools + MCPToolCatalog.itemTools + MCPToolCatalog.planTools + MCPToolCatalog.guideTools
        #expect(MCPToolCatalog.tools.map(\.name) == areas.map(\.name))
        #expect(Set(MCPToolCatalog.tools.map(\.name)).count == MCPToolCatalog.tools.count)
    }
}
