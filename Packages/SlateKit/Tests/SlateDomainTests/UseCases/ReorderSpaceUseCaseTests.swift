import Foundation
import SlateTestSupport
import Testing
@testable import SlateDomain

@Suite struct ReorderSpaceUseCaseTests {
    private let ports: Ports
    private let spies: PortSpies

    init() {
        (ports, spies) = Ports.spies()
    }

    private var order: [String] {
        spies.config.config.spaces.map(\.folder.rawValue)
    }

    @Test func aFolderGoesBeforeAnother() async throws {
        _ = try await UseCases(ports: ports).reorderSpace.execute(SpaceName(rawValue: "Archive"), to: .before(SpaceName(rawValue: "Tasks")))

        #expect(order == ["Inbox", "Archive", "Tasks", "Notes", "Daily", "Snippets"])
    }

    @Test func anOffsetSkipsTheOtherGroup() async throws {
        var config = spies.config.config
        config.spaces[1].project = ProjectInfo()
        spies.config.config = config

        _ = try await UseCases(ports: ports).reorderSpace.execute(SpaceName(rawValue: "Notes"), by: -1)

        #expect(order == ["Notes", "Inbox", "Tasks", "Daily", "Snippets", "Archive"])
    }

    @Test func anOffsetAtTheEndChangesNothing() async throws {
        _ = try await UseCases(ports: ports).reorderSpace.execute(SpaceName(rawValue: "Archive"), by: 1)

        #expect(spies.config.calls == [.spaces])
    }
}
