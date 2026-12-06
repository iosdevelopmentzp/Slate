import SwiftUI
import SlateDomain
import SlateEditor
import SlateUI

struct EditorToolbarButtons: View {
    let form: EditorToolbarForm
    let path: VaultPath
    let isWide: Bool
    let commands: EditorCommands
    @Bindable var page: EditorPageState

    @Environment(EditorStore.self) private var editor
    @Environment(AssistantStore.self) private var assistant

    var body: some View {
        switch form {
        case .full:
            HStack(spacing: TokenSpacing.l) {
                viewGroup
                noteGroup
            }
        case .compact:
            HStack(spacing: TokenSpacing.xs) {
                viewButtons
                moreMenu(withView: false)
                    .modifier(popovers)
            }
        case .minimal:
            moreMenu(withView: true)
                .modifier(popovers)
        }
    }

    private var popovers: EditorToolbarPopovers {
        EditorToolbarPopovers(path: path, page: page, onQuestion: ask(question:))
    }

    private var viewGroup: some View {
        HStack(spacing: TokenSpacing.xs) {
            viewButtons
        }
    }

    @ViewBuilder
    private var viewButtons: some View {
        BlockIconButton(systemImage: "text.magnifyingglass", hint: EditorToolbarLabels.findInNote) {
            commands.perform(.findInNote)
        }
        BlockIconButton(systemImage: "list.bullet.indent", hint: EditorToolbarLabels.headings) {
            commands.perform(.outline)
        }
        BlockIconButton(systemImage: EditorToolbarLabels.fullWidthIcon(isWide: isWide), hint: EditorToolbarLabels.fullWidth, isActive: isWide) {
            editor.toggleWide()
        }
        .accessibilityValue(isWide ? "On" : "Off")
    }

    private var noteGroup: some View {
        HStack(spacing: TokenSpacing.xs) {
            BacklinksButton(path: path, page: page)
                .popover(isPresented: $page.showsLinks, arrowEdge: .bottom) {
                    BacklinksView()
                }
            BlockIconButton(systemImage: "clock.arrow.circlepath", hint: EditorToolbarLabels.versions) {
                if page.showsHistory {
                    page.showsHistory = false
                } else {
                    page.showHistory()
                }
            }
            .popover(isPresented: $page.showsHistory, arrowEdge: .bottom) {
                HistoryView(path: path, since: page.historySince)
            }
            BlockIconMenu(systemImage: "square.and.arrow.up", hint: EditorToolbarLabels.export) {
                exportItems
            }
            BlockIconMenu(systemImage: "sparkles", hint: EditorToolbarLabels.askClaude) {
                assistantItems
            }
            .popover(isPresented: $page.asksQuestion, arrowEdge: .bottom) {
                AssistantQuestionField(onAsk: ask(question:))
            }
        }
    }

    private func moreMenu(withView: Bool) -> some View {
        BlockIconMenu(systemImage: "ellipsis", hint: EditorToolbarLabels.more) {
            if withView {
                Button("Find in Note") { commands.perform(.findInNote) }
                Button("Headings") { commands.perform(.outline) }
                Toggle("Full Width", isOn: Binding(get: { isWide }, set: { _ in editor.toggleWide() }))
                Divider()
            }
            Button("Links Here") { page.showsLinks = true }
            Button("Versions") { page.showHistory() }
            Menu("Export") { exportItems }
            Menu("Ask Claude") { assistantItems }
        }
    }

    @ViewBuilder
    private var exportItems: some View {
        Button("Export as PDF") { Task { await editor.exportPDF() } }
        Button("Export as HTML") { Task { await editor.exportHTML() } }
    }

    private var assistantItems: some View {
        AssistantMenuItems(
            prompts: assistant.prompts,
            customPrompts: assistant.customPrompts,
            onPrompt: ask(_:),
            onQuestion: { page.asksQuestion = true }
        )
    }

    private func ask(_ prompt: AssistantPrompt) {
        guard let document = editor.document else { return }
        editor.flushBody()
        assistant.ask(prompt, note: document.id, title: document.title, body: editor.text)
    }

    private func ask(question: String) {
        page.asksQuestion = false
        guard let document = editor.document else { return }
        editor.flushBody()
        assistant.ask(question: question, note: document.id, title: document.title, body: editor.text)
    }
}

#Preview("Light") {
    EditorToolbarButtons(form: .full, path: VaultPath(rawValue: "Notes/A.md"), isWide: false, commands: EditorCommands(), page: EditorPageState())
        .previewEnvironment()
        .padding()
        .preferredColorScheme(.light)
}

#Preview("Dark") {
    EditorToolbarButtons(form: .compact, path: VaultPath(rawValue: "Notes/A.md"), isWide: true, commands: EditorCommands(), page: EditorPageState())
        .previewEnvironment()
        .padding()
        .preferredColorScheme(.dark)
}
