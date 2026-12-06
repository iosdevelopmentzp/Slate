import SwiftUI
import SlateDomain
import SlateEditor
import SlateUI

struct EditorView: View {
    @Environment(EditorStore.self) private var editor
    @Environment(VaultStore.self) private var vault
    @Environment(BacklinksStore.self) private var backlinks
    @Environment(\.shellToolbarInset) private var inset
    @State private var commands = EditorCommands()
    @State private var page = EditorPageState()
    @State private var toolbarForm = EditorToolbarForm.full

    var body: some View {
        let document = editor.document
        VStack(spacing: 0) {
            ShellPageToolbar {
                EditorFoldedTitle()
            } trailing: {
                HStack(spacing: TokenSpacing.l) {
                    if let document {
                        EditorToolbarButtons(form: toolbarForm, path: document.path, isWide: editor.isWide, commands: commands, page: page)
                    }
                    EditorSaveStatus()
                }
                .modifier(EditorQuietFade())
            }
            if let document {
                EditorPage(model: model(for: document), isWide: editor.isWide, commands: commands, page: page)
            } else {
                EditorEmptyPage()
            }
        }
        .background(TokenColor.page)
        .modifier(EditorCalmWake())
        .onGeometryChange(for: CGFloat.self) { proxy in
            proxy.size.width
        } action: { width in
            let form = EditorToolbarForm.form(pageWidth: width - inset)
            guard form != toolbarForm else { return }
            toolbarForm = form
        }
    }

    private func model(for document: NoteDocument) -> EditorPageModel {
        let task = TaskLineMapper.model(for: document.header, inProject: document.path.space.map(vault.isProject) ?? false)
        let lines = FileHeaderMapper.lines(for: document) ?? []
        let linkCount = backlinks.path == document.path ? backlinks.backlinks.count : 0
        return EditorPageModel(
            id: document.id,
            path: document.path,
            isHeaderOpaque: document.isHeaderOpaque,
            metaItems: EditorMetaLineMapper.items(task: task, linkCount: linkCount, modified: document.header.updated ?? document.meta.modified, headerLines: lines.count, now: .now),
            headerLines: lines,
            collapsedSections: editor.collapsedSections
        )
    }
}

#Preview("Light") {
    EditorView()
        .previewEnvironment()
        .frame(width: 640, height: 500)
        .preferredColorScheme(.light)
}

#Preview("Dark") {
    EditorView()
        .previewEnvironment()
        .frame(width: 640, height: 500)
        .preferredColorScheme(.dark)
}
