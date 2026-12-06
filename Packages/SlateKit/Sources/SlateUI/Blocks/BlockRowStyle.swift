import SwiftUI

package enum BlockRowStyle: Equatable {
    case plain
    case card

    package var restFill: Color {
        switch self {
        case .plain: .clear
        case .card: TokenColor.cardFill
        }
    }

    package var radius: CGFloat {
        switch self {
        case .plain: TokenRadius.row
        case .card: TokenRadius.card
        }
    }

    package var horizontalPadding: CGFloat {
        switch self {
        case .plain: TokenSpacing.m
        case .card: TokenSpacing.l
        }
    }

    package var verticalPadding: CGFloat {
        switch self {
        case .plain: 0
        case .card: TokenSpacing.l
        }
    }
}
