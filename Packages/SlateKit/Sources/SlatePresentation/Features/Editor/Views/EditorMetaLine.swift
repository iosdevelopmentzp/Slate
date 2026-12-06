import SwiftUI
import SlateUI

struct EditorMetaLine: View {
    let items: [EditorMetaItem]
    let isHeaderOpaque: Bool
    let page: EditorPageState

    var body: some View {
        HStack(spacing: TokenSpacing.m) {
            ForEach(Array(items.enumerated()), id: \.element.id) { index, item in
                if index > 0 {
                    Text("·")
                        .foregroundStyle(TokenColor.textTertiary)
                        .accessibilityHidden(true)
                }
                view(for: item)
            }
        }
        .font(TokenFont.secondary)
        .foregroundStyle(TokenColor.textSecondary)
        .lineLimit(1)
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    @ViewBuilder
    private func view(for item: EditorMetaItem) -> some View {
        switch item {
        case .status(let status, let tag):
            EditorStatusMenu(status: status, tag: tag)
        case .ticket(let ticket):
            Label(ticket, systemImage: "ticket")
                .copyOnClick(ticket, label: "Ticket")
        case .branch(let branch):
            Label(branch, systemImage: "arrow.triangle.branch")
                .truncationMode(.middle)
                .copyOnClick(branch, label: "Branch")
        case .links(let text):
            Button(text) {
                page.showsLinks = true
            }
            .buttonStyle(.plain)
            .pointerStyle(.link)
            .hint("Show the notes that link here")
        case .edited(let text):
            Text(text)
                .fixedSize()
        case .headerLines(let text):
            EditorHeaderLinesButton(text: text, isOpaque: isHeaderOpaque, page: page)
        }
    }
}

#Preview("Light") {
    EditorMetaLine(items: EditorPageModel.preview.metaItems, isHeaderOpaque: false, page: EditorPageState())
        .previewEnvironment()
        .padding()
        .frame(width: 640)
        .preferredColorScheme(.light)
}

#Preview("Dark") {
    EditorMetaLine(items: EditorPageModel.preview.metaItems, isHeaderOpaque: false, page: EditorPageState())
        .previewEnvironment()
        .padding()
        .frame(width: 640)
        .preferredColorScheme(.dark)
}
