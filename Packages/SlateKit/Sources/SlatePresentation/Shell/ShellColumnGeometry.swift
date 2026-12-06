import CoreGraphics
import SlateUI

struct ShellColumnGeometry: Equatable {
    let sidebarWidth: CGFloat
    let listWidth: CGFloat
    let showsSidebar: Bool
    let showsList: Bool

    var listX: CGFloat {
        let start = showsSidebar ? sidebarWidth : 0
        return showsList ? start : start - listWidth
    }

    var detailX: CGFloat {
        (showsSidebar ? sidebarWidth : 0) + (showsList ? listWidth : 0)
    }

    static func toolbarInset(at x: CGFloat) -> CGFloat {
        max(0, TokenLayout.windowControls - x - TokenSpacing.l)
    }
}
