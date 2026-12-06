import SwiftUI

package struct HintBubble: View {
    package let text: String

    package init(text: String) {
        self.text = text
    }

    package var body: some View {
        CappedWidthLayout(maxWidth: 260) {
            Text(text)
                .font(TokenFont.meta)
                .foregroundStyle(.white)
                .multilineTextAlignment(.leading)
        }
        .padding(.horizontal, TokenSpacing.m)
        .padding(.vertical, TokenSpacing.xs)
        .background(RoundedRectangle(cornerRadius: TokenRadius.row, style: .continuous).fill(Color.black.opacity(0.82)))
        .shadow(color: TokenShadow.hint.color, radius: TokenShadow.hint.radius, y: TokenShadow.hint.y)
    }
}
