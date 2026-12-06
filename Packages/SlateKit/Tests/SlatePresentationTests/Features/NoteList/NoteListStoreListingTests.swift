import Foundation
import Synchronization
import SlateDomain
import SlateMocks
import SlateTestSupport
import Testing
@testable import SlatePresentation

@MainActor
@Suite struct NoteListStoreListingTests {
    private let harness = StoreHarness()

    private var store: NoteListStore {
        harness.noteList
    }

    private func id(_ raw: String) -> NoteID {
        NoteID(rawValue: raw)
    }

    private func seed() async throws {
        harness.seed("Inbox/Old idea.md", id: "a")
        harness.seed("Inbox/Welcome.md", id: "b", pinned: true)
        harness.seed("Tasks/Fix the crash.md", id: "c", type: "task")
        harness.seed("Tasks/Update the text.md", id: "d", type: "task")
        try await harness.index()
        await store.refresh()
    }

    @Test func aFolderCountShownBeforeTheNotesLoadUpdatesWhenTheyArrive() async throws {
        let folder = FolderPath(rawValue: "Tasks")
        let changed = Mutex(false)
        withObservationTracking {
            _ = store.count(in: folder)
            _ = store.count(in: SpaceName(rawValue: "Tasks"))
        } onChange: {
            changed.withLock { $0 = true }
        }

        try await seed()

        #expect(changed.withLock { $0 })
        #expect(store.count(in: folder) == 2)
    }

    @Test func aSelectionDoesNotRebuildTheList() async throws {
        try await seed()
        _ = store.visibleNotes
        _ = store.sections
        let builds = store.listBuildCount

        store.select(id("a"))
        store.select(id("c"))
        _ = store.visibleNotes
        _ = store.sections
        _ = store.orderVersion

        #expect(store.listBuildCount == builds)
    }

    @Test func theListIsRebuiltWhenItsInputsChange() async throws {
        try await seed()
        _ = store.visibleNotes
        var builds = store.listBuildCount

        harness.navigator.show(.space(SpaceName(rawValue: "Tasks")))
        #expect(Set(store.visibleNotes.map(\.id.rawValue)) == ["c", "d"])
        #expect(store.listBuildCount == builds + 1)
        builds = store.listBuildCount

        store.sort = .title
        #expect(store.visibleNotes.map(\.id.rawValue) == ["c", "d"])
        #expect(store.listBuildCount == builds + 1)
        builds = store.listBuildCount

        store.filterText = "crash"
        #expect(store.visibleNotes.map(\.id.rawValue) == ["c"])
        #expect(store.listBuildCount == builds + 1)
        builds = store.listBuildCount

        store.summaries.removeAll { $0.id == id("c") }
        #expect(store.visibleNotes.isEmpty)
        #expect(store.listBuildCount == builds + 1)
    }

    @Test func aNewDayRebuildsTheGroups() async throws {
        try await seed()
        let today = try #require(store.summaries.map(\.updated).max())
        store.now = { today }
        #expect(store.sections.map(\.id) == [.pinned, .today])
        let builds = store.listBuildCount

        store.now = { today.addingTimeInterval(86_400) }

        #expect(store.sections.map(\.id) == [.pinned, .yesterday])
        #expect(store.listBuildCount == builds + 1)
    }

    @Test func theSectionsFollowTheSort() async throws {
        try await seed()

        #expect(store.sections.map(\.id) == [.pinned, .today])
        #expect(store.sections.flatMap(\.notes) == store.visibleNotes)

        store.sort = .title

        #expect(store.sections.map(\.id) == [.pinned, .notes])
        #expect(store.sections.last?.notes.map(\.id.rawValue) == ["c", "a", "d"])
    }

    @Test func aNewOrderInTheSamePlaceMovesTheRowsAndANewPlaceDoesNot() async throws {
        try await seed()
        let start = store.orderVersion

        store.sort = .title
        #expect(store.orderVersion == start + 1)

        harness.navigator.show(.space(SpaceName(rawValue: "Tasks")))
        #expect(store.orderVersion == start + 1)

        await store.togglePin(id: id("d"))
        #expect(store.visibleNotes.first?.id == id("d"))
        #expect(store.orderVersion == start + 2)
    }

    @Test func theFolderCountIsTheNotesDirectlyInTheFolder() async throws {
        harness.seed("Notes/A.md", id: "a")
        harness.seed("Notes/Swift/B.md", id: "b")
        harness.seed("Notes/Swift/C.md", id: "c")
        harness.seed("Notes/Swift/Actors/D.md", id: "d")
        try await harness.index()
        await store.refresh()

        #expect(store.count(in: FolderPath(rawValue: "Notes")) == 1)
        #expect(store.count(in: FolderPath(rawValue: "Notes/Swift")) == 2)
        #expect(store.count(in: FolderPath(rawValue: "Notes/Swift/Actors")) == 1)
        #expect(store.count(in: FolderPath(rawValue: "Work")) == 0)
        #expect(store.count(in: SpaceName(rawValue: "Notes")) == 4)
        #expect(store.count(in: nil) == 4)
    }

    @Test func theFolderCountFollowsAMoveAndATrash() async throws {
        harness.seed("Notes/A.md", id: "a")
        harness.seed("Notes/B.md", id: "b")
        try await harness.index()
        await store.refresh()

        await store.moveNote(id: id("a"), toFolder: FolderPath(rawValue: "Notes/Swift"))
        #expect(store.count(in: FolderPath(rawValue: "Notes")) == 1)
        #expect(store.count(in: FolderPath(rawValue: "Notes/Swift")) == 1)

        await store.confirmTrash(id: id("b"))
        #expect(store.count(in: FolderPath(rawValue: "Notes")) == 0)
    }

    @Test func theTaskNoteOfAFolderComesFromTheTable() async throws {
        harness.seed("MyApp/ABC-1 Login/Notes.md", id: "n")
        harness.seed("MyApp/ABC-1 Login/ABC-1 Login.md", id: "t", type: "task")
        harness.seed("MyApp/ABC-2 Crash/Other.md", id: "o", type: "task")
        try await harness.index()
        await store.refresh()

        #expect(store.taskNote(in: FolderPath(rawValue: "MyApp/ABC-1 Login"))?.id == id("t"))
        #expect(store.taskNote(in: FolderPath(rawValue: "MyApp/ABC-2 Crash"))?.id == id("o"))
        #expect(store.taskNote(in: FolderPath(rawValue: "MyApp")) == nil)
    }

    @Test func theTrashListIsFilteredWhenTheTextChanges() {
        let old = TrashItem(path: VaultPath(rawValue: ".trash/Old.md"), originalPath: VaultPath(rawValue: "Notes/Old.md"), trashedAt: .now)
        let plan = TrashItem(path: VaultPath(rawValue: ".trash/Plan.md"), originalPath: VaultPath(rawValue: "Notes/Plan.md"), trashedAt: .now)
        store.trashItems = [old, plan]
        #expect(store.visibleTrash == [old, plan])

        store.filterText = "plan"

        #expect(store.visibleTrash == [plan])
    }

    @Test func actionsByIDReachTheNote() async throws {
        try await seed()

        await store.duplicateNote(id: id("a"))
        #expect(store.summaries.contains { $0.path == VaultPath(rawValue: "Inbox/Old idea 2.md") })

        store.copyPath(note: VaultPath(rawValue: "Inbox/Welcome.md"))
        store.copyLink(note: id("b"))
        #expect(harness.copied == ["/vault/Inbox/Welcome.md", "slate://open?id=b"])
        #expect(store.isListed(id("b")))
        #expect(store.isListed(id("zzz")) == false)
    }

    @Test func trashedNotesAreRestoredAndDeletedByPath() async throws {
        harness.seed("Inbox/A.md", id: "a")
        harness.seed("Inbox/B.md", id: "b")
        try await harness.index()
        await store.refresh()
        let first = try await harness.useCases.trash.execute(VaultPath(rawValue: "Inbox/A.md"))
        let second = try await harness.useCases.trash.execute(VaultPath(rawValue: "Inbox/B.md"))
        store.show(.trash)
        try await waitUntil { store.trashItems.count == 2 }

        await store.restoreItem(at: first.path)
        await store.deleteNow(at: second.path)

        #expect(store.trashItems.isEmpty)
        #expect(harness.toaster.text == "Moved to the macOS Trash")
    }
}
