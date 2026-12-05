import Foundation
import Observation
import SlateDomain

@MainActor
@Observable
final class WideNotes {
    @ObservationIgnored private let store: any KeyValueStore
    private var notes: Set<String>

    init(store: any KeyValueStore) {
        self.store = store
        notes = Set(store.decode([String].self, forKey: Keys.notes) ?? [])
    }

    func isWide(_ note: NoteID?) -> Bool {
        guard let note else { return false }
        return notes.contains(note.rawValue)
    }

    func toggle(_ note: NoteID?) {
        guard let note else { return }
        if notes.remove(note.rawValue) == nil {
            notes.insert(note.rawValue)
        }
        store.encode(notes.sorted(), forKey: Keys.notes)
    }

    private enum Keys {
        static let notes = "editor.wideNotes"
    }
}
