import Foundation
import SlateDomain
import SlateEditor

extension EditorStore {
    func savePlace() {
        guard let id = document?.id, let place = readPlace() else { return }
        notePlaces.set(place, for: id)
    }

    func restorePlace() {
        guard let id = document?.id, let place = notePlaces.place(for: id) else { return }
        placeLink.restore(place, in: text)
    }

    func startAtTop(_ id: NoteID?) {
        guard let id, id != document?.id else { return }
        startsAtTop = id
    }
}
