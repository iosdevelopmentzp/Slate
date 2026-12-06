import SwiftUI
import SlateDomain
import SlateEditor
import SlateUI

struct EditorView: View {
    @Environment(EditorStore.self) private var editor
    @Environment(SettingsStore.self) private var settings
    @Environment(Toaster.self) private var toaster
    @Environment(VaultStore.self) private var vault
    @Environment(AgentMarks.self) private var agentMarks
    @Environment(AssistantStore.self) private var assistant
    @State private var showsHistory = false
    @State private var historySince: Date?
    @State private var commands = EditorCommands()
    @FocusState private var isTitleFocused: Bool

    @State private var showsSaved = false
    @State private var showsFileHeader = true

    static let textWidth: CGFloat = 720
    static let sidePadding: CGFloat = 24

    var body: some View {
        VStack(spacing: 0) {
            ShellPageToolbar {
                saveIndicator
            }
            page
        }
        .background(Theme.surface)
    }

    @ViewBuilder
    private var page: some View {
        if let document = editor.document {
            VStack(alignment: .leading, spacing: 0) {
                if editor.hasConflict {
                    ConflictBanner(
                        onKeepMine: { Task { await editor.keepMine() } },
                        onTakeTheirs: { Task { await editor.takeTheirs() } },
                        onOpenBoth: { Task { await editor.openBoth() } }
                    )
                    .transition(.move(edge: .top).combined(with: .opacity))
                } else if let changed = agentMarks.since(document.path) {
                    AgentChangeBanner(
                        changedAt: changed.relativeDescription(to: .now),
                        onShowChanges: {
                            historySince = changed
                            showsHistory = true
                            agentMarks.markRead(document.path)
                        },
                        onDismiss: { agentMarks.markRead(document.path) }
                    )
                    .transition(.move(edge: .top).combined(with: .opacity))
                } else if let recovered = editor.recovered {
                    RecoveryBanner(
                        savedAt: recovered.savedAt.relativeDescription(to: .now),
                        onRestore: { editor.restoreRecovered() },
                        onDiscard: { editor.discardRecovered() }
                    )
                    .transition(.move(edge: .top).combined(with: .opacity))
                }
                header(for: document)
                    .frame(maxWidth: columnWidth)
                    .frame(maxWidth: .infinity)
                if assistant.state != .idle {
                    AssistantCard(
                        state: assistant.state,
                        onInsert: { answer in
                            editor.insert(answer)
                            assistant.close()
                        },
                        onCopy: { assistant.copyAnswer() },
                        onClose: { assistant.close() }
                    )
                    .padding(.horizontal, Self.sidePadding)
                    .padding(.bottom, 8)
                    .frame(maxWidth: columnWidth)
                    .frame(maxWidth: .infinity)
                    .transition(.opacity)
                }
                FormatBar(commands: commands)
                    .padding(.horizontal, Self.sidePadding)
                    .padding(.bottom, 8)
                    .frame(maxWidth: columnWidth, alignment: .leading)
                    .frame(maxWidth: .infinity)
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
                    collapsedSections: editor.collapsedSections,
                    imageRevision: editor.imageRevision
                )
                .padding(.horizontal, Self.sidePadding - 4 - RichTextEditorView.sideMargin)
                .frame(maxWidth: columnWidth)
                .frame(maxWidth: .infinity)
            }
            .animation(Theme.hoverAnimation, value: editor.hasConflict)
            .animation(Theme.hoverAnimation, value: editor.recovered)
            .background(Theme.surface)
            .onAppear {
                editor.flushBody = { [commands] in commands.flush() }
                editor.findInBody = { [commands] in commands.findIfFocused() }
                editor.findInNote = { [commands] in commands.find() }
            }
            .onChange(of: document.path) { previous, _ in
                agentMarks.markRead(previous)
            }
            .onChange(of: document.id) { _, id in
                assistant.noteChanged(to: id)
            }
            .task(id: document.path) {
                await assistant.loadPrompts()
            }
            .animation(Theme.hoverAnimation, value: assistant.state)
            .onChange(of: editor.titleFocusToken) {
                isTitleFocused = true
            }
            .onChange(of: isTitleFocused) { wasFocused, isFocused in
                guard wasFocused, isFocused == false else { return }
                editor.titleEditingEnded()
            }
            .onChange(of: editor.saveState) { _, state in
                guard case .saved = state else { return }
                withAnimation(Theme.hoverAnimation) { showsSaved = true }
            }
            .task(id: showsSaved) {
                guard showsSaved else { return }
                try? await Task.sleep(for: .seconds(1))
                withAnimation(.easeOut(duration: 0.4)) { showsSaved = false }
            }
        } else {
            EmptyStateView(systemImage: "note.text", title: "Pick a note or press ⌘N.")
                .background(Theme.surface)
        }
    }

    @ViewBuilder
    private var saveIndicator: some View {
        if case .failed = editor.saveState {
            Label("Not saved", systemImage: "exclamationmark.triangle.fill")
                .font(.caption)
                .foregroundStyle(Tint.orange.color)
                .padding(10)
                .hint("Slate could not save this note. See Activity in Settings.")
        } else if showsSaved {
            Text("Saved")
                .font(.caption)
                .foregroundStyle(.secondary)
                .padding(10)
                .transition(.opacity)
                .accessibilityLabel("Saved")
        }
    }

    private func header(for document: NoteDocument) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            titleRow(for: document)
            if let task = TaskLineMapper.model(for: document.header, inProject: document.path.space.map(vault.isProject) ?? false) {
                TaskLine(model: task) { status in
                    Task { await editor.setStatus(status) }
                }
            }
            if let lines = FileHeaderMapper.lines(for: document) {
                FileHeaderBlock(lines: lines, isOpaque: document.isHeaderOpaque, isExpanded: $showsFileHeader)
            }
        }
        .padding(.horizontal, Self.sidePadding)
        .padding(.top, TokenSpacing.m)
        .padding(.bottom, 8)
    }

    private func titleRow(for document: NoteDocument) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: 6) {
            TextField("Title", text: titleBinding, axis: .vertical)
                .textFieldStyle(.plain)
                .font(.system(size: 24, weight: .bold))
                .lineLimit(1...2)
                .focused($isTitleFocused)
                .onSubmit { editor.submitTitle() }
                .disabled(document.isHeaderOpaque)
                .simultaneousGesture(TapGesture().modifiers(.option).onEnded { editor.copyPath() })
                .accessibilityLabel("Title")
            BacklinksButton(path: document.path)
            AssistantMenu(
                prompts: assistant.prompts,
                customPrompts: assistant.customPrompts,
                onPrompt: { prompt in
                    editor.flushBody()
                    assistant.ask(prompt, note: document.id, title: document.title, body: editor.text)
                },
                onQuestion: { question in
                    editor.flushBody()
                    assistant.ask(question: question, note: document.id, title: document.title, body: editor.text)
                }
            )
            IconButton(systemImage: "text.magnifyingglass", help: "Find in this note  ⌥⌘F") {
                commands.perform(.findInNote)
            }
            .accessibilityLabel("Find in note")
            IconButton(systemImage: "list.bullet.indent", help: "Go to heading  ⇧⌘O") {
                commands.perform(.outline)
            }
            .accessibilityLabel("Headings")
            IconButton(
                systemImage: editor.isWide ? "arrow.right.and.line.vertical.and.arrow.left" : "arrow.left.and.right",
                help: editor.isWide ? "Back to the normal width  ⇧⌘0" : "Use the full width of the window  ⇧⌘0"
            ) {
                editor.toggleWide()
            }
            .accessibilityLabel("Full Width")
            .accessibilityValue(editor.isWide ? "On" : "Off")
            Menu {
                Button("Export as PDF") { Task { await editor.exportPDF() } }
                Button("Export as HTML") { Task { await editor.exportHTML() } }
            } label: {
                Image(systemName: "square.and.arrow.up")
            }
            .menuStyle(.button)
            .buttonStyle(.plain)
            .menuIndicator(.hidden)
            .foregroundStyle(.secondary)
            .frame(width: 24, height: 24)
            .hint("Export the note to Downloads")
            .accessibilityLabel("Export")
            IconButton(systemImage: "clock.arrow.circlepath", help: "Versions of this note") {
                historySince = nil
                showsHistory.toggle()
            }
            .popover(isPresented: $showsHistory, arrowEdge: .bottom) {
                HistoryView(path: document.path, since: historySince)
            }
            .accessibilityLabel("Versions")
        }
    }

    private var columnWidth: CGFloat {
        editor.isWide ? .infinity : Self.textWidth + Self.sidePadding * 2
    }

    private var project: ProjectInfo? {
        editor.document?.path.space.flatMap { vault.config.space($0)?.project }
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

    private var titleBinding: Binding<String> {
        Binding(get: { editor.titleFieldText }, set: { editor.editTitle($0) })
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
