import SwiftUI
import SlateDomain
import SlateEditor
import SlateUI

struct EditorBody: View {
    let commands: EditorCommands
    let path: VaultPath
    let collapsedSections: [String]
    var topInset: CGFloat = 0
    var foldHeight: CGFloat = 0

    @Environment(EditorStore.self) private var editor
    @Environment(SettingsStore.self) private var settings
    @Environment(VaultStore.self) private var vault

    var body: some View {
        RichTextEditorView(
            markdown: Bindable(editor).text,
            configuration: EditorConfiguration(
                textSize: CGFloat(settings.editorFontSize),
                references: ReferenceKindsMapper.kinds(project: project, ticketAddress: settings.ticketAddress)
            ),
            commands: commands,
            focus: editor.bodyFocus.map { EditorFocusRequest(token: $0.token, atStart: $0.atStart, words: $0.words, heading: $0.heading) },
            insertion: editor.insertion.map { EditorInsertion(token: $0.token, markdown: $0.markdown) },
            handlers: handlers,
            collapsedSections: collapsedSections,
            imageRevision: editor.imageRevision,
            topInset: topInset,
            scrollEdge: ScrollEdge(threshold: foldHeight),
            onScrollEdge: { [editor] isPast in editor.scrollEdgeChanged(isPast) },
            onTyping: { [editor] in editor.calmTyped() }
        )
    }

    private var project: ProjectInfo? {
        path.space.flatMap { vault.config.space($0)?.project }
    }

    private var handlers: EditorHandlers {
        let editor = editor
        let project = project
        let ticketAddress = settings.ticketAddress
        return EditorHandlers(
            didEndEditing: { editor.bodyEditingEnded() },
            resolveImage: { editor.resolveLink($0) },
            openLink: { link in
                Task {
                    switch link {
                    case .url(let target): await editor.openURL(target)
                    case .wiki(let target): await editor.openWikilink(target)
                    case .reference(let reference): await editor.openReference(reference, project: project, ticketAddress: ticketAddress)
                    }
                }
            },
            attachment: { link, action in
                switch action {
                case .quickLook: Task { await editor.attachment(link, quickLook: true) }
                case .open: Task { await editor.attachment(link, quickLook: false) }
                case .markUp: Task { await editor.markUp(link) }
                case .reveal: Task { await editor.reveal(link) }
                case .saveToDownloads: Task { await editor.saveToDownloads(link) }
                case .copyImage:
                    if let url = editor.resolveLink(link) { PasteboardWriter.writeImage(at: url) }
                }
            },
            diagram: { export, action in
                switch action {
                case .quickLook: Task { await editor.openDiagram(export.pdf, quickLook: true) }
                case .open: Task { await editor.openDiagram(export.pdf, quickLook: false) }
                case .saveToDownloads: Task { await editor.saveDiagram(export.png) }
                case .copyImage:
                    PasteboardWriter.writeImage(export.png)
                    editor.toaster.show("Copied the diagram")
                case .markUp, .reveal: break
                }
            },
            pasteImage: { data, fileExtension in Task { await editor.pasteImage(data, fileExtension: fileExtension) } },
            pasteFiles: { urls in Task { await editor.pasteFiles(urls) } },
            requestScreenshot: { kind in
                let mode: CaptureMode = switch kind {
                case .region: .region
                case .window: .window
                case .simulator: .simulator
                }
                Task { await editor.screenshot(mode) }
            },
            notice: { editor.toaster.show($0) },
            noteNames: { await editor.linkTargets() },
            collapsedSections: { editor.setCollapsedSections($0) }
        )
    }
}

#Preview("Light") {
    EditorBody(commands: EditorCommands(), path: VaultPath(rawValue: "Notes/A.md"), collapsedSections: [])
        .previewEnvironment()
        .frame(width: 640, height: 400)
        .preferredColorScheme(.light)
}

#Preview("Dark") {
    EditorBody(commands: EditorCommands(), path: VaultPath(rawValue: "Notes/A.md"), collapsedSections: [])
        .previewEnvironment()
        .frame(width: 640, height: 400)
        .preferredColorScheme(.dark)
}
