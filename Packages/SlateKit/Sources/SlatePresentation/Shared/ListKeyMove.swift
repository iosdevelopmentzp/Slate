import Foundation
import SlateDomain

enum ListKeyMove {
    static func rows(folders: [FolderPath], sections: [NoteListSection], files: [VaultPath]) -> [ListKeyRow] {
        folders.map(ListKeyRow.folder) + sections.flatMap { $0.notes.map { ListKeyRow.note($0.id) } } + files.map(ListKeyRow.file)
    }

    static func target(from current: ListKeyRow?, in rows: [ListKeyRow], by offset: Int) -> ListKeyRow? {
        guard rows.isEmpty == false, offset != 0 else { return nil }
        guard let current, let position = rows.firstIndex(of: current) else {
            return offset > 0 ? rows.first : rows.last
        }
        let next = min(max(position + offset, 0), rows.count - 1)
        return next == position ? nil : rows[next]
    }
}
