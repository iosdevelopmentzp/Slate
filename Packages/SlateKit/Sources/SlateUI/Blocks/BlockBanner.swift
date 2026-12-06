import SwiftUI

package struct BlockBanner<Actions: View>: View {
    package let role: BlockBannerRole
    package let icon: String
    package let text: String
    private let actions: Actions

    package init(role: BlockBannerRole, icon: String, text: String, @ViewBuilder actions: () -> Actions) {
        self.role = role
        self.icon = icon
        self.text = text
        self.actions = actions()
    }

    package var body: some View {
        HStack(spacing: TokenSpacing.m) {
            Image(systemName: icon)
                .font(TokenFont.iconRegular)
                .foregroundStyle(role.tint)
                .frame(width: TokenLayout.iconColumn)
                .accessibilityHidden(true)
            Text(text)
                .font(TokenFont.body)
                .foregroundStyle(TokenColor.textPrimary)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, alignment: .leading)
            HStack(spacing: TokenSpacing.xs) {
                actions
            }
        }
        .padding(.horizontal, TokenSpacing.xl)
        .padding(.vertical, TokenSpacing.m)
        .background(role.tint.opacity(TokenColor.tintFillOpacity), in: RoundedRectangle(cornerRadius: TokenRadius.card, style: .continuous))
        .accessibilityElement(children: .contain)
    }
}

package extension BlockBanner where Actions == EmptyView {

    init(role: BlockBannerRole, icon: String, text: String) {
        self.init(role: role, icon: icon, text: text) {
            EmptyView()
        }
    }
}

#Preview("Light") {
    BlockBannerPreview()
        .preferredColorScheme(.light)
}

#Preview("Dark") {
    BlockBannerPreview()
        .preferredColorScheme(.dark)
}

private struct BlockBannerPreview: View {
    var body: some View {
        VStack(spacing: TokenSpacing.m) {
            BlockBanner(role: .info, icon: "info.circle", text: "This note is open in another window.")
            BlockBanner(role: .warning, icon: "exclamationmark.triangle", text: "Slate could not save this note. Your text is safe here.") {
                BlockButton("Try Again", role: .primary, size: .small) {}
            }
            BlockBanner(role: .danger, icon: "trash", text: "This note is in the Trash.") {
                BlockButton("Restore", size: .small) {}
            }
            BlockBanner(role: .agent, icon: "wand.and.stars", text: "An agent changed this note while it was open.") {
                BlockButton("Keep Mine", size: .small) {}
                BlockButton("Show Theirs", role: .primary, size: .small) {}
            }
            BlockBanner(role: .update, icon: "arrow.down.circle", text: "A new version of Slate is ready.")
        }
        .padding(TokenSpacing.xl)
        .frame(width: 560)
        .background(TokenColor.page)
    }
}
