import SwiftUI

package extension View {

    func floatingShadow(cornerRadius: CGFloat) -> some View {
        let shadow = TokenShadow.floating
        return overlay(
            RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                .strokeBorder(TokenColor.separator, lineWidth: shadow.outlineWidth)
        )
        .shadow(color: shadow.color, radius: shadow.radius, y: shadow.y)
    }
}
