import Testing
@testable import SlateUI

@Suite struct BlockFillStateTests {
    @Test func aRowAtRestHasNoFill() {
        #expect(resolve() == .rest)
    }

    @Test func hoverAndPressShowTheirFills() {
        #expect(resolve(isHovered: true) == .hover)
        #expect(resolve(isHovered: true, isPressed: true) == .pressed)
    }

    @Test func selectionFollowsTheActiveColumn() {
        #expect(resolve(isSelected: true) == .selected)
        #expect(resolve(isSelected: true, isActiveColumn: false) == .selectedQuiet)
    }

    @Test func selectionWinsOverHoverAndPress() {
        #expect(resolve(isSelected: true, isHovered: true, isPressed: true) == .selected)
    }

    @Test func aDisabledRowIgnoresHoverAndPress() {
        #expect(resolve(isHovered: true, isPressed: true, isEnabled: false) == .rest)
    }

    private func resolve(isSelected: Bool = false, isActiveColumn: Bool = true, isHovered: Bool = false, isPressed: Bool = false, isEnabled: Bool = true) -> BlockFillState {
        BlockFillState.resolve(isSelected: isSelected, isActiveColumn: isActiveColumn, isHovered: isHovered, isPressed: isPressed, isEnabled: isEnabled)
    }
}
