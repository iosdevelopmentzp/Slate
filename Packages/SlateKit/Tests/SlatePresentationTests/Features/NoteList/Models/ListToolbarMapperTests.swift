import Foundation
import SlateDomain
import Testing
@testable import SlatePresentation

@MainActor
@Suite struct ListToolbarMapperTests {
    @Test func aSubFolderShowsOnlyItsOwnName() {
        let model = ListToolbarMapper.model(source: .folder(FolderPath(rawValue: "Work/Meetings/Weekly")), noteCount: 4)

        #expect(model.title == "Weekly")
        #expect(model.count == "4 notes")
        #expect(model.changesFolder == FolderPath(rawValue: "Work/Meetings/Weekly"))
    }

    @Test func aTopFolderShowsItsName() {
        let model = ListToolbarMapper.model(source: .space(SpaceName(rawValue: "Work")), noteCount: 1)

        #expect(model.title == "Work")
        #expect(model.count == "1 note")
        #expect(model.canSort)
        #expect(model.canCreate)
    }

    @Test func allNotesAndTheTrashHaveNoChangesButton() {
        let all = ListToolbarMapper.model(source: .all, noteCount: 59)
        let trash = ListToolbarMapper.model(source: .trash, noteCount: 3)

        #expect(all.title == "All notes")
        #expect(all.changesFolder == nil)
        #expect(trash.title == "Trash")
        #expect(trash.changesFolder == nil)
        #expect(trash.canSort == false)
        #expect(trash.canCreate == false)
    }
}
