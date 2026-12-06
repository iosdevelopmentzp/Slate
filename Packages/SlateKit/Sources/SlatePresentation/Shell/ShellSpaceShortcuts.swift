import SwiftUI
import SlateDomain

struct ShellSpaceShortcuts: View {
    @Environment(NoteListStore.self) private var noteList
    @Environment(VaultStore.self) private var vault

    var body: some View {
        ForEach(Array(vault.spaces.prefix(9).enumerated()), id: \.element.id) { position, space in
            ShellShortcutButton(key: KeyEquivalent(Character("\(position + 1)")), modifiers: .command) {
                noteList.show(.space(space.folder))
            }
        }
    }
}
