import SwiftUI
import SlateDomain
import SlateUI

struct CaptureAttachmentStrip: View {
    @Environment(CaptureStore.self) private var capture

    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: TokenSpacing.s) {
                ForEach(Array(capture.attachments.enumerated()), id: \.offset) { index, attachment in
                    HStack(spacing: TokenSpacing.xs) {
                        Image(systemName: attachment.isImage ? "photo" : "doc")
                            .font(TokenFont.iconSmall)
                            .foregroundStyle(TokenColor.textSecondary)
                            .accessibilityHidden(true)
                        Text(attachment.name)
                            .font(TokenFont.secondary)
                            .lineLimit(1)
                            .truncationMode(.middle)
                            .frame(maxWidth: CapturePanelMetrics.attachmentNameWidth, alignment: .leading)
                        BlockIconButton(systemImage: "xmark", hint: "Remove \(attachment.name)") {
                            capture.removeAttachment(at: index)
                        }
                    }
                    .padding(.leading, TokenSpacing.m)
                    .background(TokenColor.cardFill, in: RoundedRectangle(cornerRadius: TokenRadius.control, style: .continuous))
                }
            }
            .padding(.horizontal, TokenSpacing.l)
        }
        .padding(.top, TokenSpacing.m)
    }
}

#Preview("Light") {
    CaptureAttachmentStrip()
        .previewEnvironment()
        .frame(width: CapturePanelMetrics.width)
        .preferredColorScheme(.light)
}

#Preview("Dark") {
    CaptureAttachmentStrip()
        .previewEnvironment()
        .frame(width: CapturePanelMetrics.width)
        .preferredColorScheme(.dark)
}
