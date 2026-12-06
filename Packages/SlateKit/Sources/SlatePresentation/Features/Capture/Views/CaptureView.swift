import SwiftUI
import SlateDomain
import SlateUI

struct CaptureView: View {
    @Environment(CaptureStore.self) private var capture
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    let onSave: () -> Void
    let onOpen: () -> Void
    let onCancel: () -> Void

    var body: some View {
        @Bindable var capture = capture
        VStack(alignment: .leading, spacing: 0) {
            ZStack(alignment: .topLeading) {
                if capture.text.isEmpty {
                    Text("Type a note…")
                        .font(.system(size: CaptureTextView.textSize))
                        .foregroundStyle(TokenColor.textTertiary)
                        .padding(.horizontal, TokenSpacing.m)
                        .padding(.vertical, TokenSpacing.s)
                        .allowsHitTesting(false)
                }
                CaptureTextView(text: $capture.text, focusToken: capture.focusToken, onSave: onSave, onOpen: onOpen, onCancel: onCancel, onAttach: { capture.attach($0) })
            }
            .frame(minHeight: CapturePanelMetrics.textMinHeight, maxHeight: CapturePanelMetrics.textMaxHeight)
            .padding(.horizontal, TokenSpacing.l)
            .padding(.top, TokenSpacing.l)
            if capture.attachments.isEmpty == false {
                CaptureAttachmentStrip()
            }
            if capture.notice == .failed {
                BlockBanner(role: .warning, icon: CaptureNotice.failed.icon, text: CaptureNotice.failed.text)
                    .padding(.horizontal, TokenSpacing.l)
                    .padding(.top, TokenSpacing.m)
                    .transition(.opacity)
            }
            HStack(spacing: TokenSpacing.m) {
                CaptureFolderMenu()
                Spacer(minLength: TokenSpacing.m)
                CaptureStatusLine(notice: capture.notice)
                BlockButton("Save", role: .primary, size: .small, action: onSave)
                    .disabled(capture.canSave == false)
                    .accessibilityHint("Enter saves. Command Enter saves and opens the note.")
            }
            .padding(.horizontal, TokenSpacing.l)
            .padding(.vertical, TokenSpacing.m)
        }
        .overlay {
            if case .saved = capture.notice {
                CaptureSavedSign(text: capture.notice?.text ?? "")
                    .transition(.opacity)
            }
        }
        .animation(TokenMotion.reveal(reduceMotion: reduceMotion), value: capture.notice)
        .frame(width: CapturePanelMetrics.width)
        .background(TokenColor.page, in: RoundedRectangle(cornerRadius: TokenRadius.float, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: TokenRadius.float, style: .continuous)
                .strokeBorder(TokenColor.separator, lineWidth: TokenShadow.floating.outlineWidth)
        )
    }
}

#Preview("Light") {
    CaptureView(onSave: {}, onOpen: {}, onCancel: {})
        .previewEnvironment()
        .padding()
        .preferredColorScheme(.light)
}

#Preview("Dark") {
    CaptureView(onSave: {}, onOpen: {}, onCancel: {})
        .previewEnvironment()
        .padding()
        .preferredColorScheme(.dark)
}
