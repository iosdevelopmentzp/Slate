import AppKit
import SwiftUI

package enum Theme {
    package static let base = TokenColor.planeList
    package static let surface = TokenColor.page
    package static let border = TokenColor.separator
    package static let text = TokenColor.textPrimary
    package static let secondaryText = TokenColor.textSecondary
    package static let selection = TokenColor.accent
    package static let codeBackground = Color(nsColor: .quaternaryLabelColor).opacity(0.3)
    package static let hover = Color.primary.opacity(0.05)
    package static let pressedHover = Color.primary.opacity(0.08)
    package static let shadow = Color.black.opacity(0.08)
    package static let softShadow = Color.black.opacity(0.14)
    package static let scrim = Color.black.opacity(0.12)
    package static let warning = TokenColor.warning

    package static let selectionOpacityLight = 0.14
    package static let selectionOpacityDark = 0.22

    package static let fieldRadius = TokenRadius.control
    package static let pillRadius = TokenRadius.row
    package static let cardRadius = TokenRadius.card
    package static let panelRadius = TokenRadius.panel
    package static let quickNoteRadius = TokenRadius.float

    package static let cardPadding = TokenSpacing.l
    package static let cardGap = TokenSpacing.s
    package static let columnPadding = TokenSpacing.l

    package static func dynamic(light: NSColor, dark: NSColor) -> NSColor {
        TokenColor.dynamic(light: light, dark: dark)
    }

    package static let hoverAnimation = Animation.easeInOut(duration: 0.15)
    package static let sidebarAnimation = Animation.easeInOut(duration: 0.2)
}
