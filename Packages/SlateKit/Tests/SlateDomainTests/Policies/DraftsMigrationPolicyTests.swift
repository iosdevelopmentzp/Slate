import Foundation
import Testing
@testable import SlateDomain

@Suite struct DraftsMigrationPolicyTests {
    private let notes = SpaceName(rawValue: "Notes")
    private let drafts = SpaceName(rawValue: "Drafts")
    private let inbox = SpaceName(rawValue: "Inbox")

    @Test func quickNotesInNotesMoveToANewDraftsFolderAtTheTop() {
        let config = SpacesConfig(spaces: [Space(folder: notes), Space(folder: inbox)], captureSpace: notes, archiveSpace: notes)

        let migrated = DraftsMigrationPolicy.migrated(config)

        #expect(migrated?.spaces.map(\.folder) == [drafts, notes, inbox])
        #expect(migrated?.spaces.first?.icon == "square.and.pencil")
        #expect(migrated?.captureSpace == drafts)
        #expect(migrated?.archiveSpace == drafts)
    }

    @Test func anArchiveInAnotherFolderStaysThere() {
        let archive = SpaceName(rawValue: "Archive")
        let config = SpacesConfig(spaces: [Space(folder: notes), Space(folder: archive)], captureSpace: notes, archiveSpace: archive)

        #expect(DraftsMigrationPolicy.migrated(config)?.archiveSpace == archive)
    }

    @Test func quickNotesInAnotherFolderChangeNothing() {
        let config = SpacesConfig(spaces: [Space(folder: inbox), Space(folder: notes)], captureSpace: inbox, archiveSpace: notes)

        #expect(DraftsMigrationPolicy.migrated(config) == nil)
    }

    @Test func anExistingDraftsFolderChangesNothing() {
        let config = SpacesConfig(spaces: [Space(folder: notes), Space(folder: drafts)], captureSpace: notes, archiveSpace: notes)

        #expect(DraftsMigrationPolicy.migrated(config) == nil)
    }
}
