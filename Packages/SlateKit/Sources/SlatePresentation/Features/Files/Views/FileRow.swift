import SwiftUI
import SlateDomain
import SlateUI

struct FileRow: View {
    let model: FileRowModel

    @Environment(FolderFilesStore.self) private var files
    @Environment(FileViewerStore.self) private var viewer
    @Environment(Navigator.self) private var navigator
    @State private var isHovered = false
    @State private var showsVersions = false

    var body: some View {
        if files.renaming == model.id {
            nameField
        } else {
            row
        }
    }

    private var nameField: some View {
        @Bindable var files = files
        return FileNameField(
            name: $files.draftName,
            onCommit: {
                Task {
                    await viewer.flush()
                    await files.commitRename()
                }
            },
            onCancel: { files.cancelRename() }
        )
    }

    private var row: some View {
        let path = model.id
        return BlockRow(isSelected: navigator.selectedFile == path, height: TokenLayout.compactRowHeight) {
            HStack(spacing: TokenSpacing.m) {
                FileThumbnail(url: files.url(for: path), isImage: model.isImage, side: TokenLayout.controlSmall)
                Text(model.name)
                    .font(TokenFont.body)
                    .foregroundStyle(TokenColor.textPrimary)
                    .lineLimit(1)
                    .truncationMode(.middle)
                    .layoutPriority(1)
                Spacer(minLength: TokenSpacing.xs)
                Text(model.detail)
                    .font(TokenFont.meta)
                    .foregroundStyle(TokenColor.textSecondary)
                    .lineLimit(1)
                    .opacity(isHovered ? 0 : 1)
                    .overlay(alignment: .trailing) {
                        BlockIconMenu(systemImage: "ellipsis", hint: "More for \(model.name)") {
                            FileRowMenu(path: path) { showsVersions = true }
                        }
                        .opacity(isHovered ? 1 : 0)
                        .allowsHitTesting(isHovered)
                    }
                    .animation(TokenMotion.hover(isHovered: isHovered), value: isHovered)
            }
        }
        .background(TokenColor.cardFill, in: RoundedRectangle(cornerRadius: TokenRadius.row, style: .continuous))
        .onHover { isHovered = $0 }
        .onTapGesture(count: 2) { Task { await files.quickLook(path) } }
        .simultaneousGesture(TapGesture().onEnded { files.select(path) })
        .contextMenu {
            FileRowMenu(path: path) { showsVersions = true }
        }
        .onDrag { files.dragProvider(for: path) }
        .popover(isPresented: $showsVersions, arrowEdge: .trailing) {
            FileVersionsView(path: path)
        }
        .accessibilityElement(children: .combine)
        .accessibilityLabel(model.name)
        .accessibilityHint("Click to read the file, double click to look at it")
    }
}

#Preview("Light") {
    FileRow(model: .preview)
        .padding(TokenSpacing.l)
        .frame(width: 320)
        .background(TokenColor.planeList)
        .previewEnvironment()
        .preferredColorScheme(.light)
}

#Preview("Dark") {
    FileRow(model: .preview)
        .padding(TokenSpacing.l)
        .frame(width: 320)
        .background(TokenColor.planeList)
        .previewEnvironment()
        .preferredColorScheme(.dark)
}
