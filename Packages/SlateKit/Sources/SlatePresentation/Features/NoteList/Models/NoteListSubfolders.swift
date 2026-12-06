import Foundation
import SlateDomain

@MainActor
enum NoteListSubfolders {
    static func models(store: NoteListStore, vault: VaultStore) -> [FolderRowModel] {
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
