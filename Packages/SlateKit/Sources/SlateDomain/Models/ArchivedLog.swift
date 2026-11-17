import Foundation

package struct ArchivedLog: Hashable, Sendable {
    package let document: NoteDocument
    package let archive: NoteDocument
    package let count: Int

    package init(document: NoteDocument, archive: NoteDocument, count: Int) {
        self.document = document
        self.archive = archive
        self.count = count
    }
}
