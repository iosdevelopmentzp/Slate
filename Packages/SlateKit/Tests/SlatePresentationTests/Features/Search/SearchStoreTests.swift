import Foundation
import SlateDomain
import SlateTestSupport
import Testing
@testable import SlatePresentation

@MainActor
@Suite struct SearchStoreTests {
    private let harness = StoreHarness()

    private var search: SearchStore {
        harness.search
    }

    private func seed() async throws {
        harness.seed("Notes/Retain cycle.md", id: "a", title: "Retain cycle", body: "in the audio engine #audio")
        harness.seed("Tasks/Engine.md", id: "b", title: "Engine", body: "the retain cycle again\n- [ ] fix")
        harness.seed("Notes/Other.md", id: "c", title: "Other", body: "nothing")
        try await harness.index()
        await harness.noteList.refresh()
    }

    private var searchCalls: Int {
        harness.spies.index.calls.filter { if case .search = $0 { true } else { false } }.count
    }

    @Test func titleMatchesShowAtOnceThenTheIndexAnswers() async throws {
        try await seed()

        search.query = "retain"

        #expect(search.results.map(\.id.rawValue) == ["a"])
        await search.waitForResults()
        #expect(search.results.map(\.id.rawValue) == ["a", "b"])
        #expect(search.resultSet.groups.map(\.id) == ["Notes", "Tasks"])
        #expect(search.isSearching == false)
    }

    @Test func filesMatchAfterTheNotesAndOpenInTheViewer() async throws {
        try await seed()
        let log = VaultPath(rawValue: "Tasks/crash.log")
        harness.spies.files.seed(log, "a retain cycle in the player")
        try await harness.index()

        search.query = "retain"
        await search.waitForResults()

        #expect(search.fileResults.map(\.path) == [log])
        #expect(search.resultSet.order.last == .file(log))
        search.open(.file(log))
        #expect(harness.navigator.selectedFile == log)
        #expect(harness.navigator.selectedNote == nil)

        search.clear()
        #expect(search.fileResults.isEmpty)
        #expect(search.resultSet.isEmpty)
    }

    @Test func theScopeStartsAtTheListedFolder() async throws {
        try await seed()
        harness.navigator.show(.space(SpaceName(rawValue: "Tasks")))

        search.query = "retain"
        await search.waitForResults()

        #expect(search.scope == .listed)
        #expect(search.listedTitle == "Tasks")
        #expect(search.prompt == "Search in Tasks")
        #expect(search.results.map(\.id.rawValue) == ["b"])
    }

    @Test func allNotesDoesNotMoveTheList() async throws {
        try await seed()
        let tasks = ListSource.space(SpaceName(rawValue: "Tasks"))
        harness.navigator.show(tasks)
        search.query = "retain"
        await search.waitForResults()

        search.searchAllNotes()
        await search.waitForResults()

        #expect(search.scope == .all)
        #expect(search.results.count == 2)
        #expect(harness.navigator.source == tasks)
        search.clear()
        #expect(harness.navigator.source == tasks)
    }

    @Test func aNewScopeRunsTheQueryAgain() async throws {
        try await seed()
        harness.navigator.show(.space(SpaceName(rawValue: "Tasks")))
        search.query = "retain"
        await search.waitForResults()
        let before = searchCalls

        search.setScope(.all)
        await search.waitForResults()

        #expect(searchCalls == before + 1)
        #expect(harness.spies.index.calls.last == .searchFiles(SearchQuery(terms: ["retain"])))
    }

    @Test func theScopeGoesBackToTheFolderWhenTheSearchEnds() async throws {
        try await seed()
        harness.navigator.show(.space(SpaceName(rawValue: "Tasks")))
        search.query = "retain"
        search.setScope(.all)

        search.clear()

        #expect(search.scope == .listed)
    }

    @Test func anotherListedFolderRunsTheQueryAgain() async throws {
        try await seed()
        harness.navigator.show(.space(SpaceName(rawValue: "Tasks")))
        search.query = "retain"
        await search.waitForResults()

        harness.navigator.show(.space(SpaceName(rawValue: "Notes")))
        search.listedSourceChanged()
        await search.waitForResults()

        #expect(search.results.map(\.id.rawValue) == ["a"])
    }

    @Test func theHighlightMovesAndStopsAtTheEnds() async throws {
        try await seed()
        search.query = "retain"
        await search.waitForResults()
        let order = search.resultSet.order

        search.moveHighlight(by: 1)
        #expect(search.highlighted == order[0])
        search.moveHighlight(by: -1)
        #expect(search.highlighted == order[0])
        search.moveHighlight(by: 1)
        search.moveHighlight(by: 1)
        #expect(search.highlighted == order[1])
        #expect(harness.navigator.selectedNote == nil)
    }

    @Test func enterOpensTheHighlightedResult() async throws {
        try await seed()
        search.query = "retain"
        await search.waitForResults()
        harness.clearPosted()

        search.moveHighlight(by: 1)
        search.moveHighlight(by: 1)
        search.openHighlighted()

        #expect(harness.navigator.selectedNote == NoteID(rawValue: "b"))
        #expect(harness.posted == [.searchOpened(NoteID(rawValue: "b"), words: ["retain"])])
        #expect(search.isActive)
    }

    @Test func enterWithNoHighlightOpensTheFirstResult() async throws {
        try await seed()
        search.query = "engine"
        await search.waitForResults()
        harness.clearPosted()

        search.openHighlighted()

        let first = try #require(search.results.first)
        #expect(harness.navigator.selectedNote == first.id)
        #expect(harness.posted == [.searchOpened(first.id, words: ["engine"])])
    }

    @Test func aSavedNoteUpdatesItsRowWithoutRunningAgain() async throws {
        try await seed()
        search.query = "retain"
        await search.waitForResults()
        let before = searchCalls
        harness.seed("Tasks/Engine.md", id: "b", title: "Engine room", body: "the retain cycle again\n- [ ] fix")
        try await harness.index()

        harness.events.post(.noteSaved(NoteID(rawValue: "b")))
        await search.waitForResults()

        #expect(searchCalls == before)
        #expect(search.results.map(\.id.rawValue) == ["a", "b"])
        #expect(search.resultSet.groups.last?.rows.first?.title == "Engine room")
    }

    @Test func aSavedNoteOutsideTheResultsChangesNothing() async throws {
        try await seed()
        search.query = "retain"
        await search.waitForResults()
        let builds = search.resultBuildCount

        harness.events.post(.noteSaved(NoteID(rawValue: "c")))
        await search.waitForResults()

        #expect(search.resultBuildCount == builds)
    }

    @Test func rowModelsChangeOnlyWhenTheResultSetChanges() async throws {
        try await seed()
        search.query = "retain"
        await search.waitForResults()
        let builds = search.resultBuildCount

        search.moveHighlight(by: 1)
        harness.navigator.select(NoteID(rawValue: "b"))
        #expect(search.resultBuildCount == builds)

        search.query = "retain cycle"
        await search.waitForResults()
        #expect(search.resultBuildCount > builds)
    }

    @Test func filtersReachTheIndex() async throws {
        try await seed()

        search.query = "is:todo"
        await search.waitForResults()

        #expect(search.results.map(\.id.rawValue) == ["b"])
        #expect(harness.spies.index.calls.contains(.search(SearchQuery(filters: [.state(.todo)]))))
    }

    @Test func clearingEmptiesTheResults() async throws {
        try await seed()
        search.query = "retain"
        await search.waitForResults()
        search.moveHighlight(by: 1)

        search.clear()

        #expect(search.results.isEmpty)
        #expect(search.highlighted == nil)
        #expect(search.isActive == false)
    }

    @Test func openedSearchMovesTheCaretToTheMatch() async throws {
        try await seed()
        harness.navigator.select(NoteID(rawValue: "b"))
        await harness.editor.open(NoteID(rawValue: "b"))

        harness.events.post(.searchOpened(NoteID(rawValue: "b"), words: ["cycle"]))

        #expect(harness.editor.bodyFocus?.words == ["cycle"])
    }

    @Test func searchInASubFolderStaysInsideIt() async throws {
        harness.seed("Notes/Swift/Actors.md", id: "s", title: "Actors", body: "retain")
        try await seed()
        harness.navigator.show(.folder(FolderPath(rawValue: "Notes/Swift")))

        search.query = "retain"
        #expect(search.results.map(\.id.rawValue).allSatisfy { $0 == "s" })
        await search.waitForResults()

        #expect(search.results.map(\.id.rawValue) == ["s"])
        #expect(search.scopeFolder == FolderPath(rawValue: "Notes/Swift"))
        #expect(search.listedTitle == "Swift")
    }
}
