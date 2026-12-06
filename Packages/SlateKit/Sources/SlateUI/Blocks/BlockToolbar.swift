import SwiftUI

package struct BlockToolbar<Leading: View, Center: View, Trailing: View>: View {
    private let leading: Leading
    private let center: Center
    private let trailing: Trailing

    package init(@ViewBuilder leading: () -> Leading, @ViewBuilder center: () -> Center, @ViewBuilder trailing: () -> Trailing) {
        self.leading = leading()
        self.center = center()
        self.trailing = trailing()
    }

    package var body: some View {
        HStack(spacing: TokenSpacing.l) {
            leading
                .fixedSize()
            center
                .frame(maxWidth: .infinity)
            trailing
                .fixedSize()
        }
        .padding(.horizontal, TokenSpacing.l)
        .frame(height: TokenLayout.toolbarHeight)
        .background {
            Color.clear
                .contentShape(Rectangle())
                .gesture(WindowDragGesture())
                .allowsWindowActivationEvents(true)
        }
    }
}

#Preview("Light") {
    BlockToolbarPreview()
        .preferredColorScheme(.light)
}

#Preview("Dark") {
    BlockToolbarPreview()
        .preferredColorScheme(.dark)
}

private struct BlockToolbarPreview: View {
    var body: some View {
        BlockToolbar {
            HStack(spacing: TokenSpacing.xs) {
                BlockIconButton(systemImage: "chevron.left", hint: "Back") {}
                BlockIconButton(systemImage: "chevron.right", hint: "Forward") {}.disabled(true)
            }
        } center: {
            Text("Projects › Slate")
                .font(TokenFont.secondary)
                .foregroundStyle(TokenColor.textSecondary)
        } trailing: {
            HStack(spacing: TokenSpacing.xs) {
                BlockIconButton(systemImage: "text.magnifyingglass", hint: "Find in Note") {}
                BlockIconButton(systemImage: "list.bullet.indent", hint: "Headings", isActive: true) {}
            }
        }
        .frame(width: 560)
        .background(TokenColor.page)
    }
}
