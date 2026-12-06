import SwiftUI
import SlateUI

struct CaptureSavedSign: View {
    let text: String

    var body: some View {
        HStack(spacing: TokenSpacing.m) {
            Image(systemName: "checkmark.circle.fill")
                .font(TokenFont.columnTitle)
                .foregroundStyle(TokenColor.success)
                .accessibilityHidden(true)
            Text(text)
                .font(TokenFont.rowTitle)
                .foregroundStyle(TokenColor.textPrimary)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(TokenColor.page, in: RoundedRectangle(cornerRadius: TokenRadius.float, style: .continuous))
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(.updatesFrequently)
    }
}

#Preview("Light") {
    CaptureSavedSign(text: "Saved to Drafts")
        .frame(width: CapturePanelMetrics.width, height: CapturePanelMetrics.height)
        .preferredColorScheme(.light)
}

#Preview("Dark") {
    CaptureSavedSign(text: "Saved to Drafts")
        .frame(width: CapturePanelMetrics.width, height: CapturePanelMetrics.height)
        .preferredColorScheme(.dark)
}
