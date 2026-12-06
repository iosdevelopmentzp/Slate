import SwiftUI
import SlateDomain
import SlateUI

struct SubfolderCard: View {
    let model: FolderRowModel

    @Environment(NoteListStore.self) private var store
    @Environment(FolderFilesStore.self) private var files
    @State private var isDropTarget = false

    var body: some View {
        BlockRow(isDropTarget: isDropTarget, height: TokenLayout.compactRowHeight) {
            HStack(spacing: TokenSpacing.m) {
                Image(systemName: model.status == nil ? "folder.fill" : "checkmark.circle.fill")
                    .font(TokenFont.iconColumn)
                    .foregroundStyle(model.status.map { $0.tint.color } ?? model.tint.color)
                    .frame(width: TokenLayout.iconColumn)
                    .accessibilityHidden(true)
                Text(model.title)
                    .font(TokenFont.body)
                    .foregroundStyle(TokenColor.textPrimary)
                    .lineLimit(1)
                    .truncationMode(.tail)
                    .layoutPriority(1)
                Spacer(minLength: TokenSpacing.xs)
                if let status = model.status {
                    BlockChip(status.text, tint: status.tint.color)
                } else {
                    Text(model.count, format: .number)
                        .font(TokenFont.meta)
                        .foregroundStyle(TokenColor.textTertiary)
                        .monospacedDigit()
                }
            }
        }
        .background(TokenColor.cardFill, in: RoundedRectangle(cornerRadius: TokenRadius.row, style: .continuous))
        .onTapGesture { store.show(.folder(model.id)) }
        .contextMenu {
            Button("Show in Finder", systemImage: "arrow.up.forward.square") { Task { await files.reveal(folder: model.id) } }
            Button("Copy Path", systemImage: "doc.on.doc") { store.copyPath(folder: model.id) }
            Button("Copy Link", systemImage: "link") { store.copyLink(folder: model.id) }
        }
        .dropDestination(for: String.self) { items, _ in
            let ids = items.compactMap(NoteDragPayload.noteID(from:))
            guard ids.isEmpty == false else { return false }
            let folder = model.id
            Task {
                for id in ids {
                    await store.moveNote(id: id, toFolder: folder)
                }
            }
            return true
        } isTargeted: { isDropTarget = $0 }
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(.isButton)
        .accessibilityHint("Opens the folder")
    }
}

#Preview("Light") {
    SubfolderCardPreview()
        .preferredColorScheme(.light)
}

#Preview("Dark") {
    SubfolderCardPreview()
        .preferredColorScheme(.dark)
}

private struct SubfolderCardPreview: View {
    var body: some View {
        VStack(spacing: TokenSpacing.s) {
            SubfolderCard(model: .preview)
            SubfolderCard(model: .taskPreview)
        }
        .frame(width: 320)
        .padding(TokenSpacing.l)
        .background(TokenColor.planeList)
        .previewEnvironment()
    }
}
