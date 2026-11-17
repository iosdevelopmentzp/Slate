import Foundation

package struct LoggedProgress: Hashable, Sendable {
    package let document: NoteDocument
    package let entry: String
    package let archive: NoteDocument?
    package let archivedEntries: Int

    package init(document: NoteDocument, entry: String, archive: NoteDocument? = nil, archivedEntries: Int = 0) {
        self.document = document
        self.entry = entry
        self.archive = archive
        self.archivedEntries = archivedEntries
    }
}
