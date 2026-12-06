import SwiftUI
import SlateDomain

struct NoteRowMenu: View {
    let model: NoteRowModel

    @Environment(NoteListStore.self) private var store
    @Environment(VaultStore.self) private var vault
    @Environment(FolderFilesStore.self) private var files

    var body: some View {
        let id = model.id
        Button(model.isPinned ? "Unpin" : "Pin", systemImage: model.isPinned ? "pin.slash" : "pin") {
            Task { await store.togglePin(id: id) }
        }
        let targets = NoteRowMapper.moveTargets(in: model.path, among: vault.moveTargets)
        if targets.isEmpty == false {
            Menu("Move to", systemImage: "folder") {
                ForEach(targets) { target in
                    Button(target.title, systemImage: target.icon) {
                        Task { await store.moveNote(id: id, toFolder: target.id) }
                    }
                }
            }
        }
        Button("Duplicate", systemImage: "plus.square.on.square") {
            Task { await store.duplicateNote(id: id) }
        }
        Button("Show in Finder", systemImage: "arrow.up.forward.square") {
            Task { await files.reveal(model.path) }
        }
        Button("Copy Path", systemImage: "doc.on.doc") { store.copyPath(note: model.path) }
        Button("Copy Link", systemImage: "link") { store.copyLink(note: id) }
        Divider()
        Button("Move to Trash", systemImage: "trash", role: .destructive) { store.requestTrash(id) }
    }
}
