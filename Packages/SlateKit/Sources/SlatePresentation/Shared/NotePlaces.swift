import Foundation
import SlateDomain
import SlateEditor

@MainActor
final class NotePlaces {
    static let limit = 500

    private let store: any KeyValueStore
    private var entries: [Entry]

    init(store: any KeyValueStore) {
        self.store = store
        entries = store.decode([Entry].self, forKey: Keys.places) ?? []
    }

    func place(for note: NoteID?) -> EditorPlace? {
        guard let note else { return nil }
        return entries.first { $0.note == note.rawValue }?.place
    }

    func set(_ place: EditorPlace, for note: NoteID?) {
        guard let note else { return }
        let others = entries.filter { $0.note != note.rawValue }
        let updated = place == .start ? others : [Entry(note: note.rawValue, caret: place.caret, top: place.top)] + others.prefix(Self.limit - 1)
        guard updated != entries else { return }
        entries = updated
        store.encode(entries, forKey: Keys.places)
    }

    private struct Entry: Codable, Equatable {
        let note: String
        let caret: Int
        let top: Int

        var place: EditorPlace {
            EditorPlace(caret: caret, top: top)
        }
    }

    private enum Keys {
        static let places = "editor.notePlaces"
    }
}
