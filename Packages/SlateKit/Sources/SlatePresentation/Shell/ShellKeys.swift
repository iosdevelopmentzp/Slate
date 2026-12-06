import AppKit
import SwiftUI
import SlateDomain

struct ShellKeys: View {
    @Environment(ShellFocus.self) private var focus
    @Environment(WindowLayout.self) private var layout
    @Environment(NoteListStore.self) private var notes
    @Environment(VaultStore.self) private var vault
    @Environment(SearchStore.self) private var search
    @Environment(FolderFilesStore.self) private var files
    @Environment(Navigator.self) private var navigator
    @Environment(EditorStore.self) private var editor

    var body: some View {
        ShellKeyMonitor(onKey: handle, onSettle: settle, onAttach: attach, onFirstKey: firstKey)
            .frame(width: 0, height: 0)
            .accessibilityHidden(true)
    }

    private var geometry: ShellColumnGeometry {
        ShellColumnGeometry(sidebarWidth: layout.sidebarWidth, listWidth: layout.listWidth, showsSidebar: layout.showsSidebar, showsList: layout.showsList)
    }

    private var visibleColumns: [ShellColumn] {
        ShellColumn.visible(showsSidebar: layout.showsSidebar, showsList: layout.showsList, hasPage: editor.document != nil || navigator.selectedFile != nil)
    }

    private var isAsking: Bool {
        notes.confirmingTrash != nil || vault.confirmingDelete != nil || vault.editing != nil
    }

    private func attach(_ window: NSWindow) {
        focus.takeKeys = { [weak window] in
            guard let window, ShellResponders.textInputColumn(in: window, geometry: geometry)?.holdsRows == false else { return }
            ShellResponders.takeKeys(in: window)
        }
    }

    private func firstKey(_ window: NSWindow) {
        settle(window)
        focus.start(in: visibleColumns)
    }

    private func settle(_ window: NSWindow) {
        focus.textInputChanged(to: ShellResponders.textInputColumn(in: window, geometry: geometry))
    }

    private func handle(_ event: NSEvent, in window: NSWindow) -> Bool {
        guard isAsking == false else { return false }
        let modifiers = event.modifierFlags.intersection([.command, .option, .control, .shift])
        if event.keyCode == ShellKeyCode.tab {
            return tab(forward: modifiers.contains(.shift) == false, walksText: modifiers.contains(.control), modifiers: modifiers, in: window)
        }
        guard modifiers.isEmpty, (window.firstResponder is NSTextView) == false, let column = focus.column, visibleColumns.contains(column) else { return false }
        switch column {
        case .sidebar: return sidebarKey(event.keyCode)
        case .list: return listKey(event.keyCode, in: window)
        case .title, .text: return false
        }
    }

    private func tab(forward: Bool, walksText: Bool, modifiers: NSEvent.ModifierFlags, in window: NSWindow) -> Bool {
        guard modifiers.subtracting([.shift, .control]).isEmpty else { return false }
        let input = ShellResponders.textInputColumn(in: window, geometry: geometry)
        let current = input ?? (focus.column?.holdsRows == true ? focus.column : nil)
        if current == .text, walksText == false { return false }
        guard let target = ShellColumn.next(after: current, forward: forward, in: visibleColumns) else { return true }
        move(to: target, forward: forward, in: window)
        return true
    }

    private func move(to column: ShellColumn, forward: Bool, in window: NSWindow) {
        if column.holdsRows {
            ShellResponders.takeKeys(in: window)
            focus.focusByKeys(column)
            return
        }
        if ShellResponders.focus(column, in: window, geometry: geometry) {
            focus.focusByKeys(column)
            return
        }
        guard let next = ShellColumn.next(after: column, forward: forward, in: visibleColumns) else { return }
        move(to: next, forward: forward, in: window)
    }

    private func sidebarKey(_ code: UInt16) -> Bool {
        let items = SidebarKeyMove.items(folderRows: vault.folderRows, projectRows: vault.projectRows)
        let current = notes.source
        switch code {
        case ShellKeyCode.down, ShellKeyCode.up:
            if let target = SidebarKeyMove.target(from: current, in: items, by: code == ShellKeyCode.down ? 1 : -1) {
                show(target)
            }
        case ShellKeyCode.right:
            perform(SidebarKeyMove.right(from: current, in: items))
        case ShellKeyCode.left:
            perform(SidebarKeyMove.left(from: current, in: items))
        case ShellKeyCode.returnKey, ShellKeyCode.enter:
            layout.showsList = true
            focus.focusByKeys(.list)
            return true
        default:
            return false
        }
        focus.moveInSidebar(to: notes.source)
        return true
    }

    private func perform(_ action: SidebarKeyAction?) {
        switch action {
        case .expand(let folder): vault.setExpanded(folder, true)
        case .collapse(let folder): vault.setExpanded(folder, false)
        case .show(let source): show(source)
        case nil: break
        }
    }

    private func show(_ source: ListSource) {
        search.clear()
        notes.show(source)
        layout.showsList = true
    }

    private func listKey(_ code: UInt16, in window: NSWindow) -> Bool {
        switch code {
        case ShellKeyCode.down: moveInList(by: 1)
        case ShellKeyCode.up: moveInList(by: -1)
        case ShellKeyCode.returnKey, ShellKeyCode.enter: openInList(in: window)
        default: return false
        }
        return true
    }

    private func moveInList(by offset: Int) {
        guard search.isActive == false else {
            search.moveHighlight(by: offset)
            focus.focusByKeys(.list)
            return
        }
        let current = focus.listRow ?? navigator.selectedFile.map(ListKeyRow.file) ?? navigator.selectedNote.map(ListKeyRow.note)
        guard let target = ListKeyMove.target(from: current, in: listRows, by: offset) else {
            focus.focusByKeys(.list)
            return
        }
        switch target {
        case .note(let id): notes.select(id)
        case .file(let path): files.select(path)
        case .folder, .trash: break
        }
        focus.moveInList(to: target)
    }

    private var listRows: [ListKeyRow] {
        if notes.source == .trash {
            return notes.visibleTrash.map { ListKeyRow.trash($0.path) }
        }
        let folders = NoteListSubfolders.models(store: notes, vault: vault).map(\.id)
        return ListKeyMove.rows(folders: folders, sections: notes.sections, files: files.files.map(\.path))
    }

    private func openInList(in window: NSWindow) {
        if search.isActive {
            search.openHighlighted()
            move(to: .text, forward: true, in: window)
            return
        }
        switch focus.listRow {
        case .folder(let folder):
            focus.clearListRow()
            show(.showing(folder))
            focus.focusByKeys(.list)
        case .trash(let path):
            Task { await notes.restoreItem(at: path) }
        case .note, .file, nil:
            move(to: .text, forward: true, in: window)
        }
    }
}
