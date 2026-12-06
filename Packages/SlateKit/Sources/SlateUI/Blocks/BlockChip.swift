import SwiftUI

package struct BlockChip: View {
    package let text: String
    package let systemImage: String?
    package let tint: Color

    package init(_ text: String, systemImage: String? = nil, tint: Color = TokenColor.textSecondary) {
        self.text = text
        self.systemImage = systemImage
        self.tint = tint
    }

    package var body: some View {
        HStack(spacing: TokenSpacing.xxs) {
            if let systemImage {
                Image(systemName: systemImage)
            }
            Text(text)
                .lineLimit(1)
        }
        .font(TokenFont.tag)
        .foregroundStyle(tint)
        .padding(.horizontal, TokenSpacing.s)
        .padding(.vertical, TokenSpacing.xxs)
        .background(tint.opacity(TokenColor.tintFillOpacity), in: Capsule())
        .fixedSize()
    }
}

#Preview("Light") {
    BlockChipPreview()
        .preferredColorScheme(.light)
}

#Preview("Dark") {
    BlockChipPreview()
        .preferredColorScheme(.dark)
}

private struct BlockChipPreview: View {
    var body: some View {
        HStack(spacing: TokenSpacing.s) {
            BlockChip("To do")
            BlockChip("In progress", tint: TokenColor.info)
            BlockChip("In review", tint: TokenColor.warning)
            BlockChip("Done", systemImage: "checkmark", tint: TokenColor.success)
            BlockChip("Pinned", systemImage: "pin.fill")
        }
        .padding(TokenSpacing.xl)
        .background(TokenColor.page)
    }
}
