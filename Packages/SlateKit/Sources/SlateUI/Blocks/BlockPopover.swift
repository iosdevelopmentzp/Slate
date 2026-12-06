import SwiftUI

package struct BlockPopover<Content: View>: View {
    package let title: String?
    package let width: BlockPopoverWidth
    package let isFloating: Bool
    private let content: Content

    package init(title: String?, width: BlockPopoverWidth = .regular, isFloating: Bool = false, @ViewBuilder content: () -> Content) {
        self.title = title
        self.width = width
        self.isFloating = isFloating
        self.content = content()
    }

    package var body: some View {
        if isFloating {
            frame
                .background(TokenColor.page, in: RoundedRectangle(cornerRadius: TokenRadius.panel, style: .continuous))
                .floatingShadow(cornerRadius: TokenRadius.panel)
        } else {
            frame
                .presentationBackground(TokenColor.page)
        }
    }

    private var frame: some View {
        VStack(alignment: .leading, spacing: TokenSpacing.l) {
            if let title {
                Text(title)
                    .font(TokenFont.columnTitle)
                    .foregroundStyle(TokenColor.textPrimary)
                    .accessibilityAddTraits(.isHeader)
            }
            content
        }
        .padding(TokenSpacing.xl)
        .frame(width: width.points, alignment: .leading)
    }
}

#Preview("Light") {
    BlockPopoverPreview()
        .preferredColorScheme(.light)
}

#Preview("Dark") {
    BlockPopoverPreview()
        .preferredColorScheme(.dark)
}

private struct BlockPopoverPreview: View {
    var body: some View {
        BlockPopover(title: "Versions", width: .narrow, isFloating: true) {
            VStack(spacing: TokenSpacing.xxs) {
                BlockRow(isSelected: true) {
                    Text("Today, 14:03").font(TokenFont.body)
                } trailing: {
                    BlockKeyHint("now")
                }
                BlockRow {
                    Text("Yesterday, 09:12").font(TokenFont.body)
                }
            }
            BlockEmpty(systemImage: "clock.arrow.circlepath", title: "No older versions.", size: .compact)
        }
        .padding(TokenSpacing.xxxl)
        .background(TokenColor.planeList)
    }
}
