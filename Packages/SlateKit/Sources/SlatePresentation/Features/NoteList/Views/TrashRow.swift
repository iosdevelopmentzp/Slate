import SwiftUI
import SlateDomain
import SlateUI

struct TrashRow: View {
    let model: TrashRowModel

    @Environment(NoteListStore.self) private var store
    @Environment(ShellFocus.self) private var focus
    @State private var isHovered = false
    @State private var isConfirming = false

    var body: some View {
        BlockRow(isFocused: isFocused, height: nil, style: .card) {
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
                    .opacity(showsActions ? 0 : 1)
                HStack(spacing: TokenSpacing.xs) {
                    BlockButton("Restore", size: .small, action: restore)
                        .accessibilityLabel("Restore \(model.title)")
                    BlockButton("Delete Now", role: .destructive, size: .small) { isConfirming = true }
                        .accessibilityLabel("Delete \(model.title) now")
                }
                .opacity(showsActions ? 1 : 0)
                .allowsHitTesting(showsActions)
            }
            .animation(TokenMotion.hover(isHovered: showsActions), value: showsActions)
        }
    }

    private var isFocused: Bool {
        focus.ringsRows(in: .list) && focus.listRow == .trash(model.id)
    }

    private var showsActions: Bool {
        isHovered || isFocused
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
