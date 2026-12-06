import SwiftUI
import SlateDomain
import SlateUI

struct SearchResultRow: View {
    let model: SearchResultRowModel

    @Environment(SearchStore.self) private var search
    @Environment(Navigator.self) private var navigator
    @Environment(NoteListStore.self) private var store
    @Environment(ShellFocus.self) private var focus

    var body: some View {
        let isSelected = navigator.selectedNote == model.id
        BlockRow(
            isSelected: isSelected,
            isActiveColumn: isSelected && focus.isActive(.list),
            isFocused: search.highlighted == model.resultID,
            height: nil,
            style: .card,
            action: open
        ) {
            VStack(alignment: .leading, spacing: TokenSpacing.xxs) {
                HStack(spacing: TokenSpacing.xs) {
                    SearchMatchText(text: model.title, words: model.words)
                        .font(TokenFont.rowTitle)
                        .foregroundStyle(TokenColor.textPrimary)
                        .lineLimit(1)
                        .truncationMode(.tail)
                    Spacer(minLength: TokenSpacing.xs)
                    Text(model.date)
                        .font(TokenFont.meta)
                        .foregroundStyle(TokenColor.textSecondary)
                        .monospacedDigit()
                        .lineLimit(1)
                }
                .frame(minHeight: TokenLayout.controlSmall)
                SearchMatchText(text: model.excerpt, words: model.words)
                    .font(TokenFont.secondary)
                    .foregroundStyle(TokenColor.textSecondary)
                    .lineLimit(1, reservesSpace: true)
            }
        } trailing: {
            EmptyView()
        }
        .onDrag { store.dragProvider(id: model.id, path: model.path) }
        .accessibilityElement(children: .combine)
    }

    private func open() {
        focus.focusByPointer(.list)
        search.open(model.resultID)
    }
}

#Preview("Light") {
    SearchResultRow(model: .preview)
        .previewEnvironment()
        .frame(width: 320)
        .padding(TokenSpacing.l)
        .background(TokenColor.planeList)
        .preferredColorScheme(.light)
}

#Preview("Dark") {
    SearchResultRow(model: .preview)
        .previewEnvironment()
        .frame(width: 320)
        .padding(TokenSpacing.l)
        .background(TokenColor.planeList)
        .preferredColorScheme(.dark)
}
