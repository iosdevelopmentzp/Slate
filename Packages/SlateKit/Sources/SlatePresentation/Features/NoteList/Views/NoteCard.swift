import SwiftUI
import SlateDomain
import SlateUI

struct NoteCard: View {
    let model: NoteRowModel

    @Environment(NoteListStore.self) private var store
    @Environment(Navigator.self) private var navigator
    @Environment(ShellFocus.self) private var focus
    @State private var isHovered = false

    var body: some View {
        let isSelected = navigator.selectedNote == model.id
        BlockRow(
            isSelected: isSelected,
            isActiveColumn: isSelected && focus.isActive(.list),
            isFocused: isSelected && focus.listRow == nil && focus.ringsRows(in: .list),
            height: nil,
            style: .card,
            action: select
        ) {
            VStack(alignment: .leading, spacing: TokenSpacing.xxs) {
                titleLine
                if model.preview.isEmpty == false {
                    Text(model.preview)
                        .font(TokenFont.secondary)
                        .foregroundStyle(TokenColor.textSecondary)
                        .lineLimit(2)
                }
            }
        }
        .onHover { isHovered = $0 }
        .contextMenu {
            NoteRowMenu(model: model)
        }
        .onDrag { store.dragProvider(id: model.id, path: model.path) }
        .accessibilityElement(children: .contain)
        .accessibilityLabel(model.title)
        .accessibilityAddTraits(.isButton)
        .accessibilityAction(.default, select)
    }

    private func select() {
        focus.focusByPointer(.list)
        store.select(model.id)
    }

    private var titleLine: some View {
        HStack(spacing: TokenSpacing.xs) {
            Text(model.title)
                .font(TokenFont.rowTitle)
                .foregroundStyle(TokenColor.textPrimary)
                .lineLimit(1)
                .truncationMode(.tail)
            Spacer(minLength: TokenSpacing.xs)
            if model.changedByAgent {
                Image(systemName: "wand.and.stars")
                    .font(TokenFont.meta)
                    .foregroundStyle(TokenColor.agent)
                    .hint("Changed by an agent since you read it")
                    .accessibilityLabel("Changed by an agent")
            }
            trailing
        }
        .frame(minHeight: TokenLayout.controlSmall)
    }

    @ViewBuilder
    private var trailing: some View {
        if store.confirmingTrash == model.id {
            BlockConfirm(
                question: "Move to the Trash?",
                confirmTitle: "Move",
                onConfirm: { Task { await store.confirmTrash(id: model.id) } },
                onCancel: { store.cancelTrash() }
            )
            .transition(.opacity)
        } else {
            Text(model.date)
                .font(TokenFont.meta)
                .foregroundStyle(TokenColor.textSecondary)
                .monospacedDigit()
                .lineLimit(1)
                .opacity(isHovered ? 0 : 1)
                .overlay(alignment: .trailing) {
                    BlockIconMenu(systemImage: "ellipsis", hint: "More for \(model.title)") {
                        NoteRowMenu(model: model)
                    }
                    .opacity(isHovered ? 1 : 0)
                    .allowsHitTesting(isHovered)
                }
                .animation(TokenMotion.hover(isHovered: isHovered), value: isHovered)
        }
    }
}

#Preview("Light") {
    NoteCardPreview()
        .preferredColorScheme(.light)
}

#Preview("Dark") {
    NoteCardPreview()
        .preferredColorScheme(.dark)
}

private struct NoteCardPreview: View {
    var body: some View {
        VStack(spacing: TokenSpacing.s) {
            NoteCard(model: .preview)
            NoteCard(model: NoteRowModel(id: NoteID(rawValue: "empty"), path: VaultPath(rawValue: "Notes/Empty.md"), title: "A note with no text", preview: "", date: "Monday", isPinned: false))
        }
        .frame(width: 320)
        .padding(TokenSpacing.l)
        .background(TokenColor.planeList)
        .previewEnvironment()
    }
}
