import Foundation
import Testing
@testable import SlateDomain

@Suite struct SpaceIconTests {
    @Test func thereAreSixteenIconsWithUniqueSymbols() {
        #expect(SpaceIcon.allCases.count == 16)
        #expect(Set(SpaceIcon.allCases.map(\.symbol)).count == 16)
    }

    @Test func anIconIsFoundByItsNameOrItsSymbol() {
        #expect(SpaceIcon.named("Star") == .star)
        #expect(SpaceIcon.named(" star.fill ") == .star)
        #expect(SpaceIcon.named("idea") == .idea)
        #expect(SpaceIcon.named("lightbulb.fill") == .idea)
        #expect(SpaceIcon.named("rocket") == nil)
    }
}
