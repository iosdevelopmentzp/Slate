import SwiftUI

package struct TokenShadow: Equatable {
    package let opacity: Double
    package let radius: CGFloat
    package let y: CGFloat
    package let outlineWidth: CGFloat

    package init(opacity: Double, radius: CGFloat, y: CGFloat, outlineWidth: CGFloat) {
        self.opacity = opacity
        self.radius = radius
        self.y = y
        self.outlineWidth = outlineWidth
    }

    package static let floating = TokenShadow(opacity: 0.16, radius: 16, y: 6, outlineWidth: 0.5)
    package static let hint = TokenShadow(opacity: 0.08, radius: 3, y: 1, outlineWidth: 0)

    package var color: Color {
        Color.black.opacity(opacity)
    }
}
