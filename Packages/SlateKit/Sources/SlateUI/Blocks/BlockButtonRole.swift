import SwiftUI

package enum BlockButtonRole: Equatable, CaseIterable {
    case primary
    case plain
    case destructive

    package var fill: Color {
        switch self {
        case .primary: TokenColor.accent
        case .plain: TokenColor.cardFill
        case .destructive: TokenColor.danger
        }
    }

    package var foreground: Color {
        switch self {
        case .primary, .destructive: .white
        case .plain: TokenColor.textPrimary
        }
    }

    package var font: Font {
        switch self {
        case .primary, .destructive: TokenFont.rowTitle
        case .plain: TokenFont.body
        }
    }
}
