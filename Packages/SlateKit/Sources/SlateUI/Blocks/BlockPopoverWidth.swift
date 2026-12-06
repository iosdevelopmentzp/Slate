import CoreGraphics

package enum BlockPopoverWidth: Equatable, CaseIterable {
    case narrow
    case regular
    case wide

    package var points: CGFloat {
        switch self {
        case .narrow: TokenLayout.popoverNarrow
        case .regular: TokenLayout.popoverRegular
        case .wide: TokenLayout.popoverWide
        }
    }
}
