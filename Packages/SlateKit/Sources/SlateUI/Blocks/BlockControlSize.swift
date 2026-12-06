import SwiftUI

package enum BlockControlSize: Equatable {
    case small
    case regular

    package var side: CGFloat {
        switch self {
        case .small: TokenLayout.controlSmall
        case .regular: TokenLayout.controlRegular
        }
    }

    package var iconFont: Font {
        switch self {
        case .small: TokenFont.iconSmall
        case .regular: TokenFont.iconRegular
        }
    }
}
