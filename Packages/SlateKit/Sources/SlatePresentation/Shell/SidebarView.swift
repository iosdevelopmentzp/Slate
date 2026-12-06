import SwiftUI
import SlateDomain
import SlateUI

struct SidebarView: View {
    @Environment(NoteListStore.self) private var store
    @Environment(VaultStore.self) private var vault
    @Environment(FolderFilesStore.self) private var files
    @Environment(Navigator.self) private var navigator
    @Environment(\.shellToolbarInset) private var toolbarInset
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    @State private var openFolder: FolderPath?
    @State private var isFoldersDropTarget = false
    @State private var isProjectDropTarget = false
    @State private var isTopDropTarget = false

    var body: some View {
        VStack(spacing: 0) {
            topBar
            ScrollViewReader { proxy in
                folderList
                    .background(ShellKeyScroll(proxy: proxy, column: .sidebar))
                    .onChange(of: navigator.revealCount) {
                        guard let folder = store.source.folder else { return }
                        withAnimation(TokenMotion.reveal(reduceMotion: reduceMotion)) { proxy.scrollTo(folder, anchor: .center) }
                    }
                    .onChange(of: vault.editing) { _, editing in
                        guard let header = SidebarHeader.of(editing) else { return }
                        withAnimation(TokenMotion.reveal(reduceMotion: reduceMotion)) { proxy.scrollTo(header, anchor: .top) }
                    }
            }
            SidebarFoot()
        }
        .frame(maxHeight: .infinity)
        .background(TokenColor.planeSidebar)
        .background { SidebarOpenFolder(folder: $openFolder) }
    }

    private var folderList: some View {
        let selected = store.source.folder
        let dot = FolderTreeMapper.dotFolder(open: openFolder, selected: selected, expanded: vault.expanded)
        return ScrollView {
            LazyVStack(alignment: .leading, spacing: TokenSpacing.xxs) {
                SidebarSourceRow(source: .all, title: "All notes", icon: "tray.full", showsCount: true, isSelected: store.source == .all)
                    .id(ListSource.all)
                    .contextMenu {
                        Button("Show in Finder", systemImage: "arrow.up.forward.square") { Task { await files.reveal(folder: nil) } }
                        Button("Copy Path", systemImage: "doc.on.doc") { store.copyPath(folder: nil) }
                    }
                foldersHeader
                if vault.editing == .new {
                    newField(icon: "folder.fill")
                }
                rows(vault.folderRows, selected: selected, dot: dot)
                projectsHeader
                if vault.editing == .newProject {
                    newField(icon: SetProjectUseCase.projectIcon)
                }
                rows(vault.projectRows, selected: selected, dot: dot)
                if vault.projectRows.isEmpty, vault.editing != .newProject {
                    Text("A project keeps the notes, tasks and files of one code repository.")
                        .font(TokenFont.secondary)
                        .foregroundStyle(TokenColor.textSecondary)
                        .padding(.horizontal, TokenSpacing.m)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
            .padding(.horizontal, TokenSpacing.m)
            .padding(.bottom, TokenSpacing.m)
            .animation(TokenMotion.reveal(reduceMotion: reduceMotion), value: vault.folderRows)
            .animation(TokenMotion.reveal(reduceMotion: reduceMotion), value: vault.projectRows)
        }
    }

    @ViewBuilder
    private func rows(_ rows: [FolderTreeRow], selected: FolderPath?, dot: FolderPath?) -> some View {
        let anchor = FolderTreeMapper.fieldAnchor(for: vault.editing, in: rows)
        ForEach(rows) { row in
            FolderTreeItem(
                row: row,
                isSelected: row.id == selected,
                isDotFolder: row.id == dot,
                isRenaming: isRenaming(row),
                isConfirming: vault.confirmingDelete == row.id
            )
            if row.id == anchor {
                insideField
            }
        }
    }

    @ViewBuilder
    private var insideField: some View {
        switch vault.editing {
        case .newInside(let parent):
            newField(icon: "folder", level: parent.depth)
        case .newTask(let project):
            newField(icon: "checkmark.circle", level: FolderPath(space: project).depth, prompt: "ABC-123 Task title")
        default:
            EmptyView()
        }
    }

    private func newField(icon: String, level: Int = 0, prompt: String = "Folder name") -> some View {
        @Bindable var vault = vault
        return FolderNameField(
            name: $vault.draftName,
            icon: icon,
            tint: Tint.blue.color,
            level: level,
            prompt: prompt,
            onCommit: { Task { await vault.commitEdit() } },
            onCancel: { vault.cancelEdit() }
        )
    }

    private var foldersHeader: some View {
        BlockSectionHeader("Folders") {
            BlockIconButton(systemImage: "plus", hint: "New Folder (⇧⌘N)") { vault.startNewFolder() }
        }
        .background(dropLook(isFoldersDropTarget))
        .padding(.top, TokenSpacing.xl)
        .id(SidebarHeader.folders)
        .dropDestination(for: String.self) { items, _ in
            FolderDrop.accept(items, on: nil, vault: vault, notes: store)
        } isTargeted: { isFoldersDropTarget = $0 }
    }

    private var projectsHeader: some View {
        BlockSectionHeader("Projects") {
            BlockIconMenu(systemImage: "plus", hint: "New Project") {
                Button("New Project", systemImage: SetProjectUseCase.projectIcon) { vault.startNewProject() }
                Button("Import Folder…", systemImage: "square.and.arrow.down") { importFolder() }
            }
        }
        .background(dropLook(isProjectDropTarget))
        .padding(.top, TokenSpacing.xl)
        .id(SidebarHeader.projects)
        .dropDestination(for: URL.self) { urls, _ in
            let folders = urls.filter { $0.hasDirectoryPath }
            guard folders.isEmpty == false else { return false }
            Task {
                for folder in folders {
                    await vault.importProject(from: folder)
                }
            }
            return true
        } isTargeted: { isProjectDropTarget = $0 }
    }

    @ViewBuilder
    private func dropLook(_ isTargeted: Bool) -> some View {
        if isTargeted {
            let shape = RoundedRectangle(cornerRadius: TokenRadius.row, style: .continuous)
            shape.fill(TokenColor.dropFill)
                .overlay(shape.strokeBorder(TokenColor.dropStroke, lineWidth: TokenColor.dropStrokeWidth))
        }
    }

    private func isRenaming(_ row: FolderTreeRow) -> Bool {
        row.isSpace ? vault.editing == .rename(row.space) : vault.editing == .renameFolder(row.id)
    }

    private var topBar: some View {
        BlockToolbar {
            Spacer(minLength: 0)
                .frame(width: toolbarInset)
        } center: {
            Color.clear
        } trailing: {
            EmptyView()
        }
        .zoomsWindowOnDoubleClick()
        .background(isTopDropTarget ? TokenColor.dropFill : .clear)
        .dropDestination(for: String.self) { items, _ in
            FolderDrop.accept(items, on: nil, vault: vault, notes: store)
        } isTargeted: { isTopDropTarget = $0 }
    }

    private func importFolder() {
        let home = FileManager.default.homeDirectoryForCurrentUser
        guard let folder = FolderPicker.chooseFolder(directory: home, prompt: "Import", message: "Choose a folder to copy into Slate as a project. The folder itself does not change.") else { return }
        Task { await vault.importProject(from: folder) }
    }
}

#Preview("Light") {
    SidebarView()
        .previewEnvironment()
        .frame(width: 220, height: 520)
        .preferredColorScheme(.light)
}

#Preview("Dark") {
    SidebarView()
        .previewEnvironment()
        .frame(width: 220, height: 520)
        .preferredColorScheme(.dark)
}
