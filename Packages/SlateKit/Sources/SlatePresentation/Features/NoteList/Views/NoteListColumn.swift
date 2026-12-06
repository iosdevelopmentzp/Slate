import SwiftUI
import SlateDomain
import SlateUI

struct NoteListColumn: View {
    @Environment(NoteListStore.self) private var store
    @Environment(SearchStore.self) private var search
    @Environment(WindowLayout.self) private var layout
    @Environment(EditorStore.self) private var editor
    @Environment(\.shellToolbarInset) private var toolbarInset
    @State private var focusRequest = 0
    @State private var showsChanges = false

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            BlockToolbar {
                Spacer(minLength: 0)
                    .frame(width: toolbarInset)
            } center: {
                if search.isActive {
                    resultsTitle
                } else {
                    folderTitle
                }
            } trailing: {
                if search.isActive {
                    BlockButton("Done", size: .small) { search.clear() }
                        .hint("End the search (Esc)")
                } else {
                    folderButtons
                }
            }
            .zoomsWindowOnDoubleClick()
            searchArea
                .padding(.horizontal, TokenSpacing.l)
                .padding(.bottom, TokenSpacing.s)
                .background(searchShortcuts)
            NoteListView()
        }
        .background(TokenColor.planeList)
        .onChange(of: store.source) {
            search.listedSourceChanged()
        }
    }

    private var toolbarModel: ListToolbarModel {
        let count = store.source == .trash ? store.visibleTrash.count : store.visibleNotes.count
        return ListToolbarMapper.model(source: store.source, noteCount: count)
    }

    private var folderTitle: some View {
        let model = toolbarModel
        return VStack(alignment: .leading, spacing: 0) {
            if model.path.isEmpty == false {
                path(model.path)
            }
            titleLine(model.title, count: model.count)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var resultsTitle: some View {
        titleLine("Results", count: search.resultSet.countText)
            .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func titleLine(_ title: String, count: String) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: TokenSpacing.s) {
            Text(title)
                .font(TokenFont.columnTitle)
                .foregroundStyle(TokenColor.textPrimary)
                .lineLimit(1)
                .truncationMode(.tail)
                .hintWhenTruncated(title)
            Text(count)
                .font(TokenFont.meta)
                .foregroundStyle(TokenColor.textTertiary)
                .monospacedDigit()
                .lineLimit(1)
                .fixedSize()
        }
    }

    private func path(_ parts: [ListToolbarPathPart]) -> some View {
        HStack(spacing: TokenSpacing.xs) {
            ForEach(parts) { part in
                Button(part.name) {
                    store.show(.showing(part.id))
                }
                .buttonStyle(.plain)
                .font(TokenFont.secondary)
                .foregroundStyle(TokenColor.textSecondary)
                .lineLimit(1)
                .truncationMode(.middle)
                .hint("Show \(part.name)")
                if part.id != parts.last?.id {
                    Text(SearchResultMapper.pathSeparator.trimmingCharacters(in: .whitespaces))
                        .font(TokenFont.meta)
                        .foregroundStyle(TokenColor.textTertiary)
                        .accessibilityHidden(true)
                }
            }
        }
    }

    @ViewBuilder
    private var folderButtons: some View {
        let model = toolbarModel
        HStack(spacing: TokenSpacing.xs) {
            if model.canSort {
                sortMenu
            }
            if let folder = model.changesFolder {
                BlockIconButton(systemImage: "list.bullet.clipboard", hint: "Changes in this folder") {
                    showsChanges.toggle()
                }
                .popover(isPresented: $showsChanges, arrowEdge: .bottom) {
                    ChangesView(folder: folder) { path in
                        showsChanges = false
                        store.open(path)
                    }
                }
            }
            BlockIconButton(systemImage: "square.and.pencil", hint: "New Note (⌘N)") {
                Task { await store.createNote() }
            }
            .disabled(model.canCreate == false)
        }
    }

    private var sortMenu: some View {
        @Bindable var store = store
        return BlockIconMenu(systemImage: "arrow.up.arrow.down", hint: NoteSortMapper.hint(for: store.sort)) {
            Picker("Sort By", selection: $store.sort) {
                ForEach(NoteSort.allCases, id: \.self) { sort in
                    Text(NoteSortMapper.title(for: sort)).tag(sort)
                }
            }
            .pickerStyle(.inline)
        }
    }

    private var searchArea: some View {
        VStack(alignment: .leading, spacing: TokenSpacing.s) {
            searchField
            if let indexing = store.indexing {
                Text(indexing.text)
                    .font(TokenFont.meta)
                    .foregroundStyle(TokenColor.textSecondary)
                    .monospacedDigit()
                    .padding(.horizontal, TokenSpacing.m)
            }
            if search.isActive, store.source != .trash {
                SearchScopeChips()
            }
        }
    }

    @ViewBuilder
    private var searchField: some View {
        @Bindable var store = store
        @Bindable var search = search
        if store.source == .trash {
            SearchField(
                prompt: search.prompt,
                text: $store.filterText,
                keyHint: "⌘F",
                isBusy: store.isLoading,
                focusRequest: focusRequest,
                commands: SearchFieldCommands(onCancel: { store.filterText = "" })
            )
        } else {
            SearchField(
                prompt: search.prompt,
                text: $search.query,
                keyHint: "⌘F",
                progress: store.indexing?.fraction,
                isBusy: store.isLoading || search.isSearching,
                focusRequest: focusRequest,
                commands: SearchFieldCommands(
                    onMove: { search.moveHighlight(by: $0) },
                    onSubmit: { search.openHighlighted() }
                )
            )
        }
    }

    private var searchShortcuts: some View {
        ZStack {
            searchShortcut("f", modifiers: .command) { findHere() }
            searchShortcut("f", modifiers: .control) { findInNote() }
            searchShortcut("f", modifiers: [.command, .shift]) { focusSearch() }
        }
    }

    private func findHere() {
        guard editor.findInBody() == false else { return }
        focusSearch()
    }

    private func findInNote() {
        guard editor.findInNote() == false else { return }
        focusSearch()
    }

    private func focusSearch() {
        layout.showsList = true
        focusRequest += 1
    }

    private func searchShortcut(_ key: KeyEquivalent, modifiers: EventModifiers, action: @escaping () -> Void) -> some View {
        Button("", action: action)
            .keyboardShortcut(key, modifiers: modifiers)
            .opacity(0)
            .allowsHitTesting(false)
            .accessibilityHidden(true)
    }
}

#Preview("Light") {
    NoteListColumn()
        .previewEnvironment()
        .frame(width: 320, height: 520)
        .preferredColorScheme(.light)
}

#Preview("Dark") {
    NoteListColumn()
        .previewEnvironment()
        .frame(width: 320, height: 520)
        .preferredColorScheme(.dark)
}
