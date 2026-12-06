import CoreGraphics
import SlateUI

struct EditorColumnGeometry: Equatable {
    let pageWidth: CGFloat
    let isWide: Bool

    static let sidePadding = TokenSpacing.xxl
    static let narrowWidth = TokenLayout.textWidth + sidePadding * 2

    var width: CGFloat {
        isWide ? pageWidth : min(pageWidth, Self.narrowWidth)
    }

    var leading: CGFloat {
        max(0, (pageWidth - width) / 2)
    }

    var contentWidth: CGFloat {
        max(0, width - Self.sidePadding * 2)
    }
}
