import CoreGraphics
import SlateUI

enum EditorToolbarForm: Equatable {
    case full
    case compact
    case minimal

    static let minimumPathWidth: CGFloat = 160
    static let viewButtons = 3
    static let noteButtons = 4

    static var fullWidth: CGFloat {
        fixedWidth + groupWidth(viewButtons) + TokenSpacing.l + groupWidth(noteButtons)
    }

    static var compactWidth: CGFloat {
        fixedWidth + groupWidth(viewButtons + 1)
    }

    static func form(pageWidth: CGFloat) -> EditorToolbarForm {
        if pageWidth >= fullWidth { return .full }
        if pageWidth >= compactWidth { return .compact }
        return .minimal
    }

    private static var fixedWidth: CGFloat {
        let insets = TokenSpacing.l * 4
        let history = groupWidth(2)
        return insets + history + minimumPathWidth
    }

    private static func groupWidth(_ buttons: Int) -> CGFloat {
        CGFloat(buttons) * TokenLayout.controlSmall + CGFloat(max(0, buttons - 1)) * TokenSpacing.xs
    }
}
