import SwiftUI
import SlateDomain
import SlateUI

struct NoteListView: View {
    @Environment(NoteListStore.self) private var store
    @Environment(VaultStore.self) private var vault
    @Environment(Navigator.self) private var navigator
    @Environment(AgentMarks.self) private var agentMarks
    @Environment(SearchStore.self) private var search
    @Environment(FolderFilesStore.self) private var files
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    @State private var isFileDropTarget = false
    @State private var scrollTarget: NavigationPlace?

    var body: some View {
        content
            .onChange(of: navigator.revealCount) {
                scrollTarget = navigator.place
            }
    }

    @ViewBuilder
    private var content: some View {
        if store.source == .trash {
            TrashListView()
        } else if search.isActive {
            SearchResultsView()
        } else {
            notes
                .dropDestination(for: URL.self) { urls, _ in
                    let local = urls.filter(\.isFileURL)
                    guard store.source.folder != nil, local.isEmpty == false else { return false }
                    Task { await files.importFiles(local) }
                    return true
                } isTargeted: { isFileDropTarget = $0 }
                .overlay {
                    if isFileDropTarget {
                        RoundedRectangle(cornerRadius: TokenRadius.card, style: .continuous)
                            .fill(TokenColor.dropFill)
                            .strokeBorder(TokenColor.dropStroke, lineWidth: TokenColor.dropStrokeWidth)
                            .padding(TokenSpacing.xs)
                            .allowsHitTesting(false)
                    }
                }
                .task(id: store.source) {
                    await files.show(store.source.folder)
                }
        }
    }

    @ViewBuilder
    private var notes: some View {
        let sections = store.sections
        let folders = subfolders
        if let failure = store.failure, sections.isEmpty {
            BlockEmpty(systemImage: "exclamationmark.triangle", title: "Slate cannot read the notes. \(failure)", actionTitle: "Try Again") {
                Task { await store.refresh() }
            }
        } else if sections.isEmpty, folders.isEmpty, files.files.isEmpty, store.isLoading == false {
            VStack(spacing: 0) {
                BlockEmpty(systemImage: "square.and.pencil", title: "Nothing here yet.", size: .compact)
                Spacer(minLength: 0)
            }
        } else {
            ScrollViewReader { proxy in
                list(sections: sections, folders: folders)
                    .task(id: scrollTarget) { await scroll(proxy) }
                    .onChange(of: files.files) { Task { await scroll(proxy) } }
            }
        }
    }

    private func list(sections: [NoteListSection], folders: [FolderRowModel]) -> some View {
        let showsHeaders = NoteListGroupMapper.showsHeaders(sections, hasFolders: folders.isEmpty == false, hasFiles: files.files.isEmpty == false)
        let now = store.now()
        let calendar = store.calendar
        let sort = store.sort
        return ScrollView {
            LazyVStack(alignment: .leading, spacing: TokenSpacing.s) {
                if folders.isEmpty == false {
                    header("Folders", count: folders.count, isFirst: true)
                    ForEach(folders) { model in
                        SubfolderCard(model: model)
                    }
                }
                ForEach(sections) { section in
                    if showsHeaders {
                        header(section.title, isFirst: folders.isEmpty && section.id == sections.first?.id)
                    }
                    ForEach(section.notes) { summary in
                        NoteCard(model: NoteRowMapper.model(for: summary, sort: sort, now: now, calendar: calendar, changedByAgent: agentMarks.since(summary.path) != nil))
                    }
                }
                if files.files.isEmpty == false {
                    header("Files", count: files.files.count, isFirst: folders.isEmpty && sections.isEmpty)
                    ForEach(files.files, id: \.path) { meta in
                        FileRow(model: FileRowMapper.model(for: meta, now: now, calendar: calendar))
                    }
                }
            }
            .padding(.horizontal, TokenSpacing.l)
            .padding(.bottom, TokenSpacing.l)
            .animation(TokenMotion.reveal(reduceMotion: reduceMotion), value: store.orderVersion)
        }
    }

    private func header(_ title: String, count: Int? = nil, isFirst: Bool) -> some View {
        BlockSectionHeader(title, count: count)
            .padding(.top, isFirst ? 0 : TokenSpacing.xl - TokenSpacing.s)
    }

    private func scroll(_ proxy: ScrollViewProxy) async {
        guard let target = scrollTarget, isListed(target) else { return }
        await Task.yield()
        withAnimation(TokenMotion.reveal(reduceMotion: reduceMotion)) {
            if let file = target.file {
                proxy.scrollTo(file, anchor: .center)
            } else if let note = target.note {
                proxy.scrollTo(note, anchor: .center)
            }
        }
        scrollTarget = nil
    }

    private func isListed(_ place: NavigationPlace) -> Bool {
        if let file = place.file {
            return files.files.contains { $0.path == file }
        }
        guard let note = place.note else { return false }
        return store.isListed(note)
    }

    private var subfolders: [FolderRowModel] {
        guard let folder = store.source.folder else { return [] }
        let space = vault.spaces.first { $0.folder == folder.space }
        let children = vault.children(of: folder)
        guard space?.isProject == true, folder.isSpace else {
            return children.map { child in
                FolderRowMapper.model(forSubfolder: child, space: space, count: store.count(in: child))
            }
        }
        return children
            .map { child in
                FolderRowMapper.model(forTask: child, space: space, count: store.count(in: child), note: store.taskNote(in: child))
            }
            .sorted { $0.statusRank < $1.statusRank }
    }
}

#Preview("Light") {
    NoteListView()
        .previewEnvironment()
        .frame(width: 320, height: 500)
        .background(TokenColor.planeList)
        .preferredColorScheme(.light)
}

#Preview("Dark") {
    NoteListView()
        .previewEnvironment()
        .frame(width: 320, height: 500)
        .background(TokenColor.planeList)
        .preferredColorScheme(.dark)
}
