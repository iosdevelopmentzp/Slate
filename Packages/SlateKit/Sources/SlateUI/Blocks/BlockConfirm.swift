import SwiftUI

package struct BlockConfirm: View {
    package let question: String
    package let confirmTitle: String
    package let role: BlockButtonRole
    package let onConfirm: () -> Void
    package let onCancel: () -> Void
    private let timeout: BlockConfirmTimeout

    @FocusState private var isFocused: Bool

    package init(
        question: String,
        confirmTitle: String,
        role: BlockButtonRole = .destructive,
        timeout: BlockConfirmTimeout = BlockConfirmTimeout(),
        onConfirm: @escaping () -> Void,
        onCancel: @escaping () -> Void
    ) {
        self.question = question
        self.confirmTitle = confirmTitle
        self.role = role
        self.timeout = timeout
        self.onConfirm = onConfirm
        self.onCancel = onCancel
    }

    package var body: some View {
        HStack(spacing: TokenSpacing.s) {
            Text(question)
                .font(TokenFont.secondary)
                .foregroundStyle(TokenColor.textSecondary)
                .lineLimit(1)
            BlockButton("Cancel", size: .small, action: onCancel)
            BlockButton(confirmTitle, role: role, size: .small, action: onConfirm)
        }
        .fixedSize()
        .focusable()
        .focused($isFocused)
        .focusEffectDisabled()
        .onKeyPress(.escape) {
            onCancel()
            return .handled
        }
        .onAppear { isFocused = true }
        .task { await timeout.run(onExpire: onCancel) }
    }
}

#Preview("Light") {
    BlockConfirmPreview()
        .preferredColorScheme(.light)
}

#Preview("Dark") {
    BlockConfirmPreview()
        .preferredColorScheme(.dark)
}

private struct BlockConfirmPreview: View {
    var body: some View {
        VStack(alignment: .trailing, spacing: TokenSpacing.m) {
            BlockRow(keepsTrailing: true) {
                Text("Meeting notes").font(TokenFont.body)
            } trailing: {
                BlockConfirm(question: "Move to the Trash?", confirmTitle: "Move to Trash", onConfirm: {}, onCancel: {})
            }
            BlockConfirm(question: "Restore this version?", confirmTitle: "Restore", role: .primary, onConfirm: {}, onCancel: {})
        }
        .padding(TokenSpacing.xl)
        .frame(width: 460)
        .background(TokenColor.planeList)
    }
}
