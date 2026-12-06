import SwiftUI
import SlateDomain
import SlateEditor
import SlateUI

struct FileViewerView: View {
    @Environment(FileViewerStore.self) private var viewer
    @Environment(FolderFilesStore.self) private var files
    @Environment(SettingsStore.self) private var settings
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var showsVersions = false

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            ShellPageToolbar {
                if let path = viewer.path {
                    toolbarButtons(for: path)
                }
            }
            GeometryReader { proxy in
                column(geometry: EditorColumnGeometry(pageWidth: proxy.size.width, isWide: viewer.content == .preview))
            }
        }
        .background(TokenColor.page)
    }

    private func column(geometry: EditorColumnGeometry) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            VStack(spacing: 0) {
                if viewer.hasConflict {
                    BlockBanner(role: .warning, icon: "exclamationmark.triangle", text: "This file changed on disk. Your text is not saved yet.") {
                        BlockButton("Keep Mine", role: .primary, size: .small) {
                            Task { await viewer.keepMine() }
                        }
                        BlockButton("Take Theirs", size: .small) {
                            Task { await viewer.takeTheirs() }
                        }
                    }
                    .padding(.horizontal, EditorColumnGeometry.sidePadding)
                    .padding(.top, TokenSpacing.m)
                    .transition(TokenMotion.revealTransition(edge: .top, reduceMotion: reduceMotion))
                }
            }
            .animation(TokenMotion.reveal(reduceMotion: reduceMotion), value: viewer.hasConflict)
            if let path = viewer.path, let meta = viewer.meta {
                header(path: path, meta: meta)
            }
            content
                .padding(.horizontal, contentPadding)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .frame(width: geometry.width)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    private var contentPadding: CGFloat {
        switch viewer.content {
        case .text: EditorColumnGeometry.sidePadding - TokenSpacing.xs - RichTextEditorView.sideMargin
        case .preview: EditorColumnGeometry.sidePadding
        case .loading, .missing: 0
        }
    }

    private func toolbarButtons(for path: VaultPath) -> some View {
        HStack(spacing: TokenSpacing.xs) {
            if FilePageLineMapper.isPreviewOnly(viewer.content) {
                BlockChip("Preview only", systemImage: "eye", tint: TokenColor.info)
                    .hint("Slate shows this file but cannot change it. Open it in its app to change it.")
                    .padding(.trailing, TokenSpacing.xs)
            }
            BlockIconButton(systemImage: "eye", hint: "Quick Look") {
                Task { await files.quickLook(path) }
            }
            BlockIconButton(systemImage: "macwindow", hint: "Open in Its App") {
                Task { await files.open(path) }
            }
            BlockIconButton(systemImage: "arrow.up.forward.square", hint: "Show in Finder") {
                Task { await files.reveal(path) }
            }
            BlockIconButton(systemImage: "clock.arrow.circlepath", hint: "Versions") {
                showsVersions.toggle()
            }
            .popover(isPresented: $showsVersions, arrowEdge: .bottom) {
                FileVersionsView(path: path)
            }
        }
    }

    private func header(path: VaultPath, meta: FileMeta) -> some View {
        HStack(alignment: .center, spacing: TokenSpacing.l) {
            FileThumbnail(url: files.url(for: path), isImage: AttachmentPolicy.isImage(path.fileName))
            VStack(alignment: .leading, spacing: TokenSpacing.xxs) {
                Text(path.fileName)
                    .font(TokenFont.pageTitle)
                    .foregroundStyle(TokenColor.textPrimary)
                    .lineLimit(2)
                    .truncationMode(.middle)
                    .textSelection(.enabled)
                Text(FilePageLineMapper.detail(for: meta, now: .now))
                    .font(TokenFont.secondary)
                    .foregroundStyle(TokenColor.textSecondary)
                    .lineLimit(1)
            }
            Spacer(minLength: 0)
        }
        .padding(.horizontal, EditorColumnGeometry.sidePadding)
        .padding(.top, TokenSpacing.m)
        .padding(.bottom, TokenSpacing.l)
    }

    @ViewBuilder
    private var content: some View {
        switch viewer.content {
        case .loading:
            ProgressView()
                .controlSize(.small)
        case .text:
            PlainTextEditorView(
                text: Bindable(viewer).text,
                textSize: CGFloat(settings.editorFontSize) - 1,
                resetToken: viewer.textToken
            )
        case .preview:
            if let url = viewer.url {
                FilePreview(url: url, token: viewer.previewToken)
                    .clipShape(RoundedRectangle(cornerRadius: TokenRadius.card, style: .continuous))
                    .padding(.bottom, TokenSpacing.xxl)
            }
        case .missing:
            BlockEmpty(systemImage: "questionmark.folder", title: "This file is gone.")
        }
    }
}

#Preview("Light") {
    FileViewerView()
        .previewEnvironment()
        .frame(width: 640, height: 480)
        .preferredColorScheme(.light)
}

#Preview("Dark") {
    FileViewerView()
        .previewEnvironment()
        .frame(width: 640, height: 480)
        .preferredColorScheme(.dark)
}
