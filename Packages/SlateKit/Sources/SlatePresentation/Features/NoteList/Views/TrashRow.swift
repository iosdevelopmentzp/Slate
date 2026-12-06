import SwiftUI
import SlateDomain
import SlateUI

struct TrashRow: View {
    let model: TrashRowModel

    @Environment(NoteListStore.self) private var store
    @State private var isHovered = false
    @State private var isConfirming = false

    var body: some View {
        BlockRow(height: nil, style: .card) {
            VStack(alignment: .leading, spacing: TokenSpacing.xxs) {
                Text(model.title)
                    .font(TokenFont.rowTitle)
                    .foregroundStyle(TokenColor.textPrimary)
                    .lineLimit(1)
                secondLine
                    .frame(minHeight: TokenLayout.controlSmall, alignment: .leading)
            }
        }
        .onHover { isHovered = $0 }
        .contextMenu {
            Button("Restore", systemImage: "arrow.uturn.backward", action: restore)
            Button("Delete Now", systemImage: "trash", role: .destructive) { isConfirming = true }
        }
        .accessibilityElement(children: .contain)
        .accessibilityLabel(model.title)
    }

    @ViewBuilder
    private var secondLine: some View {
        if isConfirming {
            BlockConfirm(
                question: "Delete it now?",
                confirmTitle: "Delete Now",
                onConfirm: {
                    isConfirming = false
                    let path = model.id
                    Task { await store.deleteNow(at: path) }
                },
                onCancel: { isConfirming = false }
            )
        } else {
            ZStack(alignment: .leading) {
                Text(model.detail)
                    .font(TokenFont.secondary)
                    .foregroundStyle(TokenColor.textSecondary)
                    .lineLimit(1)
                    .opacity(isHovered ? 0 : 1)
                HStack(spacing: TokenSpacing.xs) {
                    BlockButton("Restore", size: .small, action: restore)
                        .accessibilityLabel("Restore \(model.title)")
                    BlockButton("Delete Now", role: .destructive, size: .small) { isConfirming = true }
                        .accessibilityLabel("Delete \(model.title) now")
                }
                .opacity(isHovered ? 1 : 0)
                .allowsHitTesting(isHovered)
            }
            .animation(TokenMotion.hover(isHovered: isHovered), value: isHovered)
        }
    }

    private func restore() {
        let path = model.id
        Task { await store.restoreItem(at: path) }
    }
}

#Preview("Light") {
    TrashRow(model: .preview)
        .frame(width: 320)
        .padding(TokenSpacing.l)
        .background(TokenColor.planeList)
        .previewEnvironment()
        .preferredColorScheme(.light)
}

#Preview("Dark") {
    TrashRow(model: .preview)
        .frame(width: 320)
        .padding(TokenSpacing.l)
        .background(TokenColor.planeList)
        .previewEnvironment()
        .preferredColorScheme(.dark)
}
