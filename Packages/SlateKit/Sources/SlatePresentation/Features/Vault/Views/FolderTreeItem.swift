import SwiftUI
import SlateDomain
import SlateUI

struct FolderTreeItem: View {
    let row: FolderTreeRow
    let isSelected: Bool
    let isDotFolder: Bool
    let isRenaming: Bool
    let isConfirming: Bool

    @Environment(VaultStore.self) private var vault
    @Environment(NoteListStore.self) private var notes
    @Environment(SearchStore.self) private var search
    @Environment(FolderFilesStore.self) private var files
    @Environment(WindowLayout.self) private var layout
    @Environment(ShellFocus.self) private var focus
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    @State private var isDropTarget = false

    var body: some View {
        if isRenaming {
            @Bindable var vault = vault
            FolderNameField(
                name: $vault.draftName,
                icon: row.icon,
                tint: row.tint.color,
                level: row.level,
                onCommit: { Task { await vault.commitEdit() } },
                onCancel: { vault.cancelEdit() }
            )
        } else {
            let look = FolderRowMapper.look(isSelected: isSelected, isDropTarget: isDropTarget, isDotFolder: isDotFolder)
            let count = notes.count(in: row.id)
            BlockRow(
                isSelected: look.isSelected,
                isActiveColumn: look.isSelected && focus.isActive(.sidebar),
                isDropTarget: look.isDropTarget,
                isFocused: look.isSelected && focus.ringsRows(in: .sidebar),
                action: show,
                doubleAction: { vault.startRename(folder: row.id) }
            ) {
                if isConfirming {
                    confirmation(count: count)
                        .transition(.opacity)
                } else {
                    FolderRow(
                        title: row.title,
                        icon: row.icon,
                        tint: row.tint.color,
                        level: row.level,
                        disclosure: row.disclosure,
                        count: count,
                        showsDot: look.showsDot,
                        onToggle: { vault.setExpanded(row.id, vault.isExpanded(row.id) == false) }
                    )
                }
            }
            .animation(TokenMotion.reveal(reduceMotion: reduceMotion), value: isConfirming)
            .contextMenu { menu }
            .onDrag { FolderDragPayload.provider(for: row.id) }
            .dropDestination(for: String.self) { items, _ in
                FolderDrop.accept(items, on: row.id, vault: vault, notes: notes)
            } isTargeted: { isDropTarget = $0 }
            .accessibilityElement(children: isConfirming ? .contain : .combine)
            .accessibilityAddTraits(look.isSelected ? [.isButton, .isSelected] : .isButton)
        }
    }

    private func confirmation(count: Int) -> some View {
        ViewThatFits(in: .horizontal) {
            confirm(FolderRowMapper.shortDeleteQuestion(for: row))
            confirm("Delete?")
            confirm("")
        }
        .frame(maxWidth: .infinity, alignment: .trailing)
        .padding(.leading, FolderRowLayout.leadingInset(level: row.level))
        .hint(FolderRowMapper.deleteQuestion(for: row, count: count))
    }

    private func confirm(_ question: String) -> some View {
        BlockConfirm(
            question: question,
            confirmTitle: "Delete",
            onConfirm: { Task { await vault.confirmDelete(folder: row.id) } },
            onCancel: { vault.cancelDelete() }
        )
    }

    private var menu: some View {
        FolderMenu(
            model: row,
            canMoveUp: vault.canMove(row.space, by: -1),
            canMoveDown: vault.canMove(row.space, by: 1),
            onNewInside: { vault.startNewFolder(in: row.id) },
            onRename: { vault.startRename(folder: row.id) },
            onColor: { color in Task { await vault.setColor(color, for: row.space) } },
            onIcon: { icon in Task { await vault.setIcon(icon, for: row.space) } },
            onMove: { offset in Task { await vault.move(row.space, by: offset) } },
            onProject: { isProject in Task { await vault.setProject(isProject, for: row.space) } },
            onNewTask: { vault.startNewTask(in: row.space) },
            onLinkRepository: { linkRepository() },
            onReveal: { Task { await files.reveal(folder: row.id) } },
            onCopyPath: { notes.copyPath(folder: row.id) },
            onCopyLink: { notes.copyLink(folder: row.id) },
            onDelete: { vault.requestDelete(folder: row.id) }
        )
    }

    private func show() {
        focus.focusByPointer(.sidebar)
        search.clear()
        notes.show(.showing(row.id))
        layout.showsList = true
    }

    private func linkRepository() {
        let home = FileManager.default.homeDirectoryForCurrentUser
        guard let folder = FolderPicker.chooseFolder(directory: home, prompt: "Link", message: "Choose the code repository of \(row.space.rawValue).") else { return }
        Task { await vault.linkRepository(folder, to: row.space) }
    }
}

#Preview("Light") {
    FolderTreeItem(row: .preview, isSelected: false, isDotFolder: true, isRenaming: false, isConfirming: false)
        .previewEnvironment()
        .padding(TokenSpacing.m)
        .frame(width: 220)
        .background(TokenColor.planeSidebar)
        .preferredColorScheme(.light)
}

#Preview("Dark") {
    FolderTreeItem(row: .preview, isSelected: false, isDotFolder: false, isRenaming: false, isConfirming: true)
        .previewEnvironment()
        .padding(TokenSpacing.m)
        .frame(width: 220)
        .background(TokenColor.planeSidebar)
        .preferredColorScheme(.dark)
}
