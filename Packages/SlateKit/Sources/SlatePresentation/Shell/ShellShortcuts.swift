import SwiftUI
import SlateDomain
import SlateUI

struct ShellShortcuts: View {
    @Environment(NoteListStore.self) private var noteList
    @Environment(EditorStore.self) private var editor
    @Environment(WindowLayout.self) private var layout
    @Environment(VaultStore.self) private var vault
    @Environment(SearchStore.self) private var search
    @Environment(\.openSettings) private var openSettings

    var body: some View {
        ZStack {
            shortcut("n", modifiers: .command) { Task { await noteList.createNote() } }
            shortcut("n", modifiers: [.command, .shift]) { newFolder() }
            shortcut("p", modifiers: [.command, .shift]) {
                guard let selected = noteList.selected else { return }
                Task { await noteList.togglePin(selected) }
            }
            shortcut(",", modifiers: .command) { openSettings() }
            shortcut("0", modifiers: .command) { layout.showsSidebar.toggle() }
            shortcut("0", modifiers: [.command, .option]) { layout.showsList.toggle() }
            shortcut("0", modifiers: [.command, .shift]) { editor.toggleWide() }
            shortcut("[", modifiers: [.command, .shift]) { cycleFolder(by: -1) }
            shortcut("]", modifiers: [.command, .shift]) { cycleFolder(by: 1) }
            shortcut(.upArrow, modifiers: [.command, .option]) { selectNeighbour(-1) }
            shortcut(.downArrow, modifiers: [.command, .option]) { selectNeighbour(1) }
            shortcut(.upArrow, modifiers: .command) {
                if TextFocus.isEditingText { TextFocus.send(#selector(NSResponder.moveToBeginningOfDocument(_:))) } else { selectNeighbour(-1) }
            }
            shortcut(.downArrow, modifiers: .command) {
                if TextFocus.isEditingText { TextFocus.send(#selector(NSResponder.moveToEndOfDocument(_:))) } else { selectNeighbour(1) }
            }
            shortcut(.delete, modifiers: .command) {
                if TextFocus.isEditingText {
                    TextFocus.send(#selector(NSResponder.deleteToBeginningOfLine(_:)))
                } else if let selected = noteList.selected {
                    noteList.requestTrash(selected.id)
                }
            }
            ShellSpaceShortcuts()
        }
    }

    private func newFolder() {
        layout.showsSidebar = true
        vault.startNewFolder()
    }

    private func cycleFolder(by offset: Int) {
        noteList.show(ListSource.cycle(from: noteList.source, spaces: vault.spaces.map(\.folder), by: offset))
    }

    private func selectNeighbour(_ offset: Int) {
        noteList.selectNeighbour(offset, in: search.isActive ? search.results.map(\.summary) : nil)
    }

    private func shortcut(_ key: KeyEquivalent, modifiers: EventModifiers, action: @escaping () -> Void) -> some View {
        ShellShortcutButton(key: key, modifiers: modifiers, action: action)
    }
}
