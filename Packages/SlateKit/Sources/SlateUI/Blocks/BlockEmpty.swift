import SwiftUI

package struct BlockEmpty: View {
    package let systemImage: String
    package let title: String
    package let actionTitle: String?
    package let shortcut: String?
    package let size: BlockEmptySize
    package let action: () -> Void

    package init(systemImage: String, title: String, actionTitle: String? = nil, shortcut: String? = nil, size: BlockEmptySize = .page, action: @escaping () -> Void = {}) {
        self.systemImage = systemImage
        self.title = title
        self.actionTitle = actionTitle
        self.shortcut = shortcut
        self.size = size
        self.action = action
    }

    package var body: some View {
        switch size {
        case .page: page
        case .compact: compact
        }
    }

    private var page: some View {
        VStack(spacing: TokenSpacing.l) {
            Image(systemName: systemImage)
                .font(TokenFont.pageTitle.weight(.regular))
                .foregroundStyle(TokenColor.textTertiary)
                .accessibilityHidden(true)
            Text(title)
                .font(TokenFont.body)
                .foregroundStyle(TokenColor.textSecondary)
                .multilineTextAlignment(.center)
            if let actionTitle {
                BlockButton(actionTitle, role: .primary, action: action)
            }
            if let shortcut {
                BlockKeyHint(shortcut)
            }
        }
        .padding(TokenSpacing.xxxl)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    private var compact: some View {
        HStack(spacing: TokenSpacing.s) {
            Image(systemName: systemImage)
                .font(TokenFont.iconRegular)
                .foregroundStyle(TokenColor.textTertiary)
                .accessibilityHidden(true)
            Text(title)
                .font(TokenFont.secondary)
                .foregroundStyle(TokenColor.textSecondary)
                .fixedSize(horizontal: false, vertical: true)
            Spacer(minLength: TokenSpacing.xs)
            if let actionTitle {
                BlockButton(actionTitle, size: .small, action: action)
            }
            if let shortcut {
                BlockKeyHint(shortcut)
            }
        }
        .padding(.horizontal, TokenSpacing.l)
        .padding(.vertical, TokenSpacing.xl)
    }
}

#Preview("Light") {
    BlockEmptyPreview()
        .preferredColorScheme(.light)
}

#Preview("Dark") {
    BlockEmptyPreview()
        .preferredColorScheme(.dark)
}

private struct BlockEmptyPreview: View {
    var body: some View {
        HStack(spacing: 0) {
            VStack(spacing: 0) {
                BlockEmpty(systemImage: "square.and.pencil", title: "Nothing here yet.", actionTitle: "New Note", shortcut: "⌘N", size: .compact)
                BlockEmpty(systemImage: "magnifyingglass", title: "No notes match.", size: .compact)
                Spacer()
            }
            .frame(width: 320, height: 360)
            .background(TokenColor.planeList)
            BlockEmpty(systemImage: "note.text", title: "Pick a note or make a new one.", actionTitle: "New Note", shortcut: "⌘N")
                .frame(width: 360, height: 360)
                .background(TokenColor.page)
        }
    }
}
