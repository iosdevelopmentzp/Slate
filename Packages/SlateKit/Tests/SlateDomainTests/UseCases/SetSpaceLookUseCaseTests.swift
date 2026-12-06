import Foundation
import SlateTestSupport
import Testing
@testable import SlateDomain

@Suite struct SetSpaceLookUseCaseTests {
    private let ports: Ports
    private let spies: PortSpies

    init() {
        (ports, spies) = Ports.spies()
    }

    @Test func theLookIsSetOnTheConfigReadFresh() async throws {
        var outside = spies.config.config
        outside.spaces[1].color = .red
        spies.config.config = outside

        let saved = try await UseCases(ports: ports).setSpaceLook.execute(SpaceName(rawValue: "Notes"), color: .green, icon: "star.fill")

        #expect(saved.space(SpaceName(rawValue: "Tasks"))?.color == .red)
        #expect(spies.config.config.space(SpaceName(rawValue: "Notes"))?.color == .green)
        #expect(spies.config.config.space(SpaceName(rawValue: "Notes"))?.icon == "star.fill")
        #expect(spies.config.calls == [.spaces, .saveSpaces(saved.spaces.map(\.folder))])
    }

    @Test func aMissingColourKeepsTheColour() async throws {
        _ = try await UseCases(ports: ports).setSpaceLook.execute(SpaceName(rawValue: "Notes"), icon: "book.fill")

        #expect(spies.config.config.space(SpaceName(rawValue: "Notes"))?.color == .blue)
    }

    @Test func anUnknownFolderIsRefused() async {
        await #expect(throws: VaultEditError.noFolder("Gone")) {
            try await UseCases(ports: ports).setSpaceLook.execute(SpaceName(rawValue: "Gone"), color: .red)
        }
        #expect(spies.config.calls == [.spaces])
    }
}
