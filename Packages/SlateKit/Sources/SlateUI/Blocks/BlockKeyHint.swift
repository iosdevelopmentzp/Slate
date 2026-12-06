import SwiftUI

package struct BlockKeyHint: View {
    package let keys: String

    package init(_ keys: String) {
        self.keys = keys
    }

    package var body: some View {
        Text(keys)
            .font(TokenFont.meta)
            .monospacedDigit()
            .foregroundStyle(TokenColor.textTertiary)
            .lineLimit(1)
            .fixedSize()
    }
}

#Preview("Light") {
    BlockKeyHintPreview()
        .preferredColorScheme(.light)
}

#Preview("Dark") {
    BlockKeyHintPreview()
        .preferredColorScheme(.dark)
}

private struct BlockKeyHintPreview: View {
    var body: some View {
        HStack(spacing: TokenSpacing.l) {
            BlockKeyHint("⌘N")
            BlockKeyHint("⌥⌘F")
            BlockKeyHint("⏎ Save · ⌘⏎ Save and Open")
        }
        .padding(TokenSpacing.xl)
        .background(TokenColor.page)
    }
}
