import Foundation
import Testing
@testable import SlateDomain

@Suite struct SpaceOrderPolicyTests {
    private let spaces = [
        Space(folder: SpaceName(rawValue: "A")),
        Space(folder: SpaceName(rawValue: "P"), project: ProjectInfo()),
        Space(folder: SpaceName(rawValue: "B")),
        Space(folder: SpaceName(rawValue: "C")),
    ]

    private func names(_ place: SpacePlace, moving name: String) throws -> [String] {
        try SpaceOrderPolicy.reordered(spaces, moving: SpaceName(rawValue: name), to: place).map(\.folder.rawValue)
    }

    @Test func firstAndLastStayInsideTheGroup() throws {
        #expect(try names(.first, moving: "C") == ["C", "A", "P", "B"])
        #expect(try names(.last, moving: "A") == ["P", "B", "C", "A"])
    }

    @Test func beforeAndAfterAnotherFolder() throws {
        #expect(try names(.before(SpaceName(rawValue: "B")), moving: "C") == ["A", "P", "C", "B"])
        #expect(try names(.after(SpaceName(rawValue: "C")), moving: "A") == ["P", "B", "C", "A"])
    }

    @Test func anotherGroupIsRefused() {
        #expect(throws: VaultEditError.otherGroup("A", "P")) {
            try names(.before(SpaceName(rawValue: "P")), moving: "A")
        }
    }

    @Test func anOffsetFindsTheNeighbourOfTheSameGroup() {
        #expect(SpaceOrderPolicy.place(of: SpaceName(rawValue: "B"), by: -1, in: spaces) == .before(SpaceName(rawValue: "A")))
        #expect(SpaceOrderPolicy.place(of: SpaceName(rawValue: "P"), by: 1, in: spaces) == nil)
    }

    @Test func thePositionCountsOnlyTheGroup() {
        #expect(SpaceOrderPolicy.position(of: SpaceName(rawValue: "B"), in: spaces) == 2)
        #expect(SpaceOrderPolicy.position(of: SpaceName(rawValue: "P"), in: spaces) == 1)
    }
}
