import SwiftUI
import SlateDomain
import SlateUI

struct FileSearchRow: View {
    let model: FileSearchRowModel

    @Environment(SearchStore.self) private var search
    @Environment(Navigator.self) private var navigator
    @Environment(FolderFilesStore.self) private var files
    @Environment(ShellFocus.self) private var focus

    var body: some View {
        let isSelected = navigator.selectedFile == model.id
        BlockRow(
            isSelected: isSelected,
            isActiveColumn: isSelected && focus.isActive(.list),
            isFocused: search.highlighted == model.resultID,
            height: nil,
            style: .card,
            action: open
        ) {
            HStack(alignment: .top, spacing: TokenSpacing.m) {
                FileThumbnail(url: files.url(for: model.id), isImage: model.isImage, side: TokenLayout.controlSmall)
                VStack(alignment: .leading, spacing: TokenSpacing.xxs) {
                    SearchMatchText(text: model.name, words: model.words)
                        .font(TokenFont.rowTitle)
                        .foregroundStyle(TokenColor.textPrimary)
                        .lineLimit(1)
                        .truncationMode(.middle)
                        .frame(minHeight: TokenLayout.controlSmall)
                    SearchMatchText(text: model.excerpt, words: model.words)
                        .font(TokenFont.secondary)
                        .foregroundStyle(TokenColor.textSecondary)
                        .lineLimit(1, reservesSpace: true)
                }
            }
        } trailing: {
            EmptyView()
        }
        .accessibilityElement(children: .combine)
    }

    private func open() {
        focus.focusByPointer(.list)
        search.open(model.resultID)
    }
}

#Preview("Light") {
    FileSearchRow(model: .preview)
        .previewEnvironment()
        .frame(width: 320)
        .padding(TokenSpacing.l)
        .background(TokenColor.planeList)
        .preferredColorScheme(.light)
}

#Preview("Dark") {
    FileSearchRow(model: .preview)
        .previewEnvironment()
        .frame(width: 320)
        .padding(TokenSpacing.l)
        .background(TokenColor.planeList)
        .preferredColorScheme(.dark)
}
