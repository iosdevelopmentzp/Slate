import SwiftUI

package struct ToastView: View {
    package let text: String
    package let role: ToastRole
    package let actionTitle: String?
    package let countdown: Duration?
    package let action: () -> Void

    @State private var remaining: CGFloat = 1

    package init(text: String, role: ToastRole = .info, actionTitle: String? = nil, countdown: Duration? = nil, action: @escaping () -> Void = {}) {
        self.text = text
        self.role = role
        self.actionTitle = actionTitle
        self.countdown = countdown
        self.action = action
    }

    package var body: some View {
        HStack(alignment: .center, spacing: TokenSpacing.m) {
            Image(systemName: role.systemImage)
                .font(TokenFont.iconColumn)
                .foregroundStyle(role.tint)
                .frame(width: TokenLayout.iconColumn)
                .accessibilityHidden(true)
            Text(text)
                .font(TokenFont.body)
                .foregroundStyle(TokenColor.textPrimary)
                .lineLimit(2)
                .multilineTextAlignment(.leading)
                .fixedSize(horizontal: false, vertical: true)
            if let actionTitle {
                BlockButton(actionTitle, role: .plain, size: .small, action: action)
            }
        }
        .padding(.horizontal, TokenSpacing.l)
        .padding(.vertical, TokenSpacing.l)
        .background(alignment: .bottomLeading) {
            if countdown != nil {
                GeometryReader { proxy in
                    Capsule()
                        .fill(role.tint)
                        .frame(width: proxy.size.width * remaining, height: TokenSpacing.xxs)
                        .frame(maxHeight: .infinity, alignment: .bottom)
                }
                .padding(.horizontal, TokenSpacing.l)
                .padding(.bottom, TokenSpacing.xs)
                .accessibilityHidden(true)
            }
        }
        .background(TokenColor.page, in: RoundedRectangle(cornerRadius: TokenRadius.float, style: .continuous))
        .floatingShadow(cornerRadius: TokenRadius.float)
        .onAppear {
            guard let countdown else { return }
            withAnimation(.linear(duration: Double(countdown.components.seconds))) {
                remaining = 0
            }
        }
    }
}

#Preview("Light") {
    ToastPreview()
        .preferredColorScheme(.light)
}

#Preview("Dark") {
    ToastPreview()
        .preferredColorScheme(.dark)
}

private struct ToastPreview: View {
    var body: some View {
        VStack(spacing: TokenSpacing.l) {
            ToastView(text: "Link copied", role: .success)
                .frame(maxWidth: TokenLayout.popoverRegular)
            ToastView(text: "Moved to the Trash", role: .success, actionTitle: "Undo", countdown: .seconds(5))
            ToastView(text: "Slate found no such note")
            ToastView(text: "The backup failed. Check the git address in Settings and try again.", role: .error)
        }
        .padding(TokenSpacing.xxl)
        .background(TokenColor.page)
    }
}
