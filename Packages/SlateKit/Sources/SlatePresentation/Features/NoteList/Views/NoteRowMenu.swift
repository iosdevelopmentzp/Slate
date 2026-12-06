import SwiftUI
import SlateDomain

struct NoteRowMenu: View {
    let model: NoteRowModel

    @Environment(NoteListStore.self) private var store
    @Environment(VaultStore.self) private var vault
    @Environment(FolderFilesStore.self) private var files

    var body: some View {
        ForEach(MenuNoteCommand.cardMenu) { command in
            if command.startsGroup {
                Divider()
            }
            item(command)
        }
    }

    @ViewBuilder
    private func item(_ command: MenuNoteCommand) -> some View {
        let id = model.id
        let title = command.title(isPinned: model.isPinned)
        let image = command.systemImage(isPinned: model.isPinned)
        switch command {
        case .pin:
            Button(title, systemImage: image) { Task { await store.togglePin(id: id) } }
        case .moveTo:
            let targets = NoteRowMapper.moveTargets(in: model.path, among: vault.moveTargets)
            if targets.isEmpty == false {
                Menu(title, systemImage: image) {
                    ForEach(targets) { target in
                        Button(target.title, systemImage: target.icon) {
                            Task { await store.moveNote(id: id, toFolder: target.id) }
                        }
                    }
                }
            }
        case .duplicate:
            Button(title, systemImage: image) { Task { await store.duplicateNote(id: id) } }
        case .showInFinder:
            Button(title, systemImage: image) { Task { await files.reveal(model.path) } }
        case .copyPath:
            Button(title, systemImage: image) { store.copyPath(note: model.path) }
        case .copyLink:
            Button(title, systemImage: image) { store.copyLink(note: id) }
        case .moveToTrash:
            Button(title, systemImage: image, role: .destructive) { store.requestTrash(id) }
        case .versions, .findInNote, .exportPDF, .exportHTML:
            EmptyView()
        }
    }
}
