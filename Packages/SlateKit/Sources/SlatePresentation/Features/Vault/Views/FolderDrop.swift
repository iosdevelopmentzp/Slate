import Foundation
import SlateDomain

@MainActor
enum FolderDrop {

    static func accept(_ items: [String], on folder: FolderPath?, vault: VaultStore, notes: NoteListStore) -> Bool {
        if let moved = items.lazy.compactMap(FolderDragPayload.folder(from:)).first {
            guard FolderMovePolicy.target(of: moved, into: folder) != nil else { return false }
            Task { await vault.move(folder: moved, into: folder) }
            return true
        }
        let ids = items.compactMap(NoteDragPayload.noteID(from:))
        guard let folder, ids.isEmpty == false else { return false }
        Task {
            for id in ids {
                await notes.moveNote(id: id, toFolder: folder)
            }
        }
        return true
    }
}
