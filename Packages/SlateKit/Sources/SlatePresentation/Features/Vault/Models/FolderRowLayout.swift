import CoreGraphics
import SlateUI

enum FolderRowLayout {
    static let indent = TokenSpacing.xl
    static let disclosureWidth = TokenLayout.iconColumn + TokenSpacing.xxs
    static let disclosureHeight = TokenLayout.controlSmall
    static let dot = TokenSpacing.s

    static func leadingInset(level: Int) -> CGFloat {
        CGFloat(max(level, 0)) * indent
    }

    static func iconOffset(level: Int) -> CGFloat {
        leadingInset(level: level) + disclosureWidth + TokenSpacing.xs
    }
}
