import SwiftUI

package struct BlockIconMenu<Items: View>: View {
    package let systemImage: String
    package let hint: String
    package let size: BlockControlSize
    private let items: () -> Items

    package init(systemImage: String, hint: String, size: BlockControlSize = .small, @ViewBuilder items: @escaping () -> Items) {
        self.systemImage = systemImage
        self.hint = hint
        self.size = size
        self.items = items
    }

    package var body: some View {
        Menu {
            BlockDeferredItems(build: items)
        } label: {
            Image(systemName: systemImage)
        }
        .menuStyle(.button)
        .buttonStyle(BlockIconButtonStyle(size: size))
        .menuIndicator(.hidden)
        .fixedSize()
        .hint(hint)
        .accessibilityLabel(hint)
    }
}

private struct BlockDeferredItems<Content: View>: View {
    let build: () -> Content

    var body: some View {
        build()
    }
}

#Preview("Light") {
    BlockIconMenuPreview()
        .preferredColorScheme(.light)
}

#Preview("Dark") {
    BlockIconMenuPreview()
        .preferredColorScheme(.dark)
}

private struct BlockIconMenuPreview: View {
    var body: some View {
        HStack(spacing: TokenSpacing.l) {
            BlockIconMenu(systemImage: "arrow.up.arrow.down", hint: "Sort") {
                Button("Date Edited") {}
                Button("Title") {}
            }
            BlockIconMenu(systemImage: "ellipsis", hint: "More", size: .regular) {
                Button("Move to Trash") {}
            }
            BlockIconMenu(systemImage: "sparkles", hint: "Ask Claude") {
                Button("Summarise") {}
            }
            .disabled(true)
        }
        .padding(TokenSpacing.xl)
        .background(TokenColor.planeList)
    }
}
