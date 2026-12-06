import AppKit
import SwiftUI

package enum TokenColor {
    package static let planeSidebar = Color(nsColor: dynamic(light: NSColor(white: 0.935, alpha: 1), dark: NSColor(white: 0.115, alpha: 1)))
    package static let planeList = Color(nsColor: dynamic(light: NSColor(white: 0.955, alpha: 1), dark: NSColor(white: 0.135, alpha: 1)))
    package static let page = Color(nsColor: dynamic(light: NSColor(white: 1, alpha: 1), dark: NSColor(white: 0.19, alpha: 1)))

    package static let cardFill = Color(nsColor: dynamic(light: .black.withAlphaComponent(0.04), dark: .white.withAlphaComponent(0.06)))
    package static let hoverFill = Color(nsColor: dynamic(light: .black.withAlphaComponent(0.06), dark: .white.withAlphaComponent(0.08)))
    package static let pressedFill = Color(nsColor: dynamic(light: .black.withAlphaComponent(0.10), dark: .white.withAlphaComponent(0.12)))
    package static let selectionFill = Color(nsColor: dynamicAccent(light: 0.16, dark: 0.26))
    package static let selectionFillQuiet = Color(nsColor: dynamic(light: .black.withAlphaComponent(0.08), dark: .white.withAlphaComponent(0.10)))
    package static let dropFill = Color(nsColor: dynamicAccent(light: 0.20, dark: 0.20))
    package static let dropStroke = Color.accentColor
    package static let dropStrokeWidth: CGFloat = 1.5
    package static let matchFill = Color(nsColor: dynamic(light: .systemYellow.withAlphaComponent(0.35), dark: .systemYellow.withAlphaComponent(0.30)))

    package static let textPrimary = Color(nsColor: .labelColor)
    package static let textSecondary = Color(nsColor: .secondaryLabelColor)
    package static let textTertiary = Color(nsColor: .tertiaryLabelColor)
    package static let separator = Color(nsColor: .separatorColor)
    package static let accent = Color.accentColor

    package static let success = Color.green
    package static let warning = Color.orange
    package static let danger = Color.red
    package static let info = Color.blue
    package static let agent = Color.purple
    package static let tintFillOpacity = 0.12
    package static let disabledOpacity = 0.4
    package static let focusRingWidth: CGFloat = 2

    package static func dynamic(light: NSColor, dark: NSColor) -> NSColor {
        NSColor(name: nil) { appearance in
            appearance.bestMatch(from: [.aqua, .darkAqua]) == .darkAqua ? dark : light
        }
    }

    private static func dynamicAccent(light: CGFloat, dark: CGFloat) -> NSColor {
        NSColor(name: nil) { appearance in
            let alpha = appearance.bestMatch(from: [.aqua, .darkAqua]) == .darkAqua ? dark : light
            return NSColor.controlAccentColor.withAlphaComponent(alpha)
        }
    }
}
