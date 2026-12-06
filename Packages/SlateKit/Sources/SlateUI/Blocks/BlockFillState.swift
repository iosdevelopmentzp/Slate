import SwiftUI

package enum BlockFillState: Equatable, CaseIterable {
    case rest
    case hover
    case pressed
    case selected
    case selectedQuiet

    package static func resolve(isSelected: Bool, isActiveColumn: Bool, isHovered: Bool, isPressed: Bool, isEnabled: Bool) -> BlockFillState {
        if isSelected {
            return isActiveColumn ? .selected : .selectedQuiet
        }
        guard isEnabled else { return .rest }
        if isPressed {
            return .pressed
        }
        return isHovered ? .hover : .rest
    }

    package var fill: Color {
        switch self {
        case .rest: .clear
        case .hover: TokenColor.hoverFill
        case .pressed: TokenColor.pressedFill
        case .selected: TokenColor.selectionFill
        case .selectedQuiet: TokenColor.selectionFillQuiet
        }
    }
}
