import SwiftUI
import SlateUI

struct CaptureStatusLine: View {
    let notice: CaptureNotice?

    var body: some View {
        if notice == .draftKept, let notice {
            HStack(spacing: TokenSpacing.xs) {
                Image(systemName: notice.icon)
                    .accessibilityHidden(true)
                Text(notice.text)
            }
            .font(TokenFont.meta)
            .foregroundStyle(TokenColor.textSecondary)
            .lineLimit(1)
            .fixedSize()
            Text("·")
                .font(TokenFont.meta)
                .foregroundStyle(TokenColor.textTertiary)
                .accessibilityHidden(true)
        }
        BlockKeyHint("⏎ Save · ⌘⏎ Save and open · Esc Close")
    }
}

#Preview("Light") {
    VStack(alignment: .trailing, spacing: TokenSpacing.m) {
        HStack(spacing: TokenSpacing.m) { CaptureStatusLine(notice: nil) }
        HStack(spacing: TokenSpacing.m) { CaptureStatusLine(notice: .draftKept) }
    }
    .padding(TokenSpacing.xl)
    .background(TokenColor.page)
    .preferredColorScheme(.light)
}

#Preview("Dark") {
    HStack(spacing: TokenSpacing.m) { CaptureStatusLine(notice: .draftKept) }
        .padding(TokenSpacing.xl)
        .background(TokenColor.page)
        .preferredColorScheme(.dark)
}
