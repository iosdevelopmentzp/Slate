import Foundation
import Observation
import Synchronization
import SlateDomain
import SlateMocks
import SlateTestSupport
import Testing
@testable import SlatePresentation

@MainActor
@Suite struct VaultStoreTests {
    private let harness = StoreHarness()

    private var vault: VaultStore {
        harness.vault
    }

    @Test func refreshLoadsTheFolders() async {
        await vault.refresh()

        #expect(vault.spaces.map(\.folder.rawValue) == ["Inbox", "Tasks", "Notes", "Daily", "Snippets", "Archive"])
    }

    @Test func createShowsTheNewFolder() async {
        let created = await vault.create(named: "Reading")

        #expect(created)
        #expect(vault.spaces.last?.folder == SpaceName(rawValue: "Reading"))
        #expect(harness.navigator.source == .space(SpaceName(rawValue: "Reading")))
    }

    @Test func failedCreateIsLogged() async {
        let created = await vault.create(named: "Inbox")

        #expect(created == false)
        #expect(harness.activity.events.map(\.title) == ["Cannot create the folder"])
    }

    @Test func renameFollowsTheShownFolderAndAnnouncesTheRescan() async {
        await vault.refresh()
        harness.navigator.show(.space(SpaceName(rawValue: "Archive")))

        await vault.rename(SpaceName(rawValue: "Archive"), to: "Done")

        #expect(harness.navigator.source == .space(SpaceName(rawValue: "Done")))
        #expect(harness.posted.suffix(2) == [.indexUpdated, .vaultRescanned])
    }

    @Test func openFolderShowsTheFolderAndOpensItsParents() async {
        harness.spies.files.seedFolder(FolderPath(rawValue: "Tasks/Clients/Old"))
        await vault.refresh()

        vault.open(folder: FolderPath(rawValue: "tasks/clients/old"))

        #expect(harness.navigator.source == .folder(FolderPath(rawValue: "Tasks/Clients/Old")))
        #expect(vault.isExpanded(FolderPath(rawValue: "Tasks")))
        #expect(vault.isExpanded(FolderPath(rawValue: "Tasks/Clients")))
    }

    @Test func revealShowsTheFolderOpensItsParentsAndCountsTheRequest() async {
        harness.spies.files.seedFolder(FolderPath(rawValue: "Tasks/Clients/Old"))
        await vault.refresh()

        vault.reveal(FolderPath(rawValue: "Tasks/Clients/Old"))

        #expect(harness.navigator.source == .folder(FolderPath(rawValue: "Tasks/Clients/Old")))
        #expect(harness.navigator.revealCount == 1)
        #expect(vault.isExpanded(FolderPath(rawValue: "Tasks")))
        #expect(vault.isExpanded(FolderPath(rawValue: "Tasks/Clients")))
        #expect(vault.isExpanded(FolderPath(rawValue: "Tasks/Clients/Old")) == false)
    }

    @Test func revealOfATopFolderShowsItsSpace() async {
        await vault.refresh()

        vault.reveal(FolderPath(rawValue: "Notes"))

        #expect(harness.navigator.source == .space(SpaceName(rawValue: "Notes")))
    }

    @Test func revealWithoutAFolderShowsAllNotes() async {
        await vault.refresh()
        harness.navigator.show(.space(SpaceName(rawValue: "Notes")))

        vault.reveal(nil)

        #expect(harness.navigator.source == .all)
        #expect(harness.navigator.revealCount == 1)
    }

    @Test func openFolderThatDoesNotExistSaysSo() async {
        await vault.refresh()
        harness.navigator.show(.space(SpaceName(rawValue: "Notes")))

        vault.open(folder: FolderPath(rawValue: "Gone"))

        #expect(harness.navigator.source == .space(SpaceName(rawValue: "Notes")))
        #expect(harness.toaster.text == "Slate found no such folder")
    }

    @Test func aFolderDroppedOnAnotherFolderMovesFollowsTheListAndCanBeUndone() async throws {
        harness.spies.files.seedFolder(FolderPath(rawValue: "Notes/Clients"))
        await vault.refresh()
        harness.navigator.show(.folder(FolderPath(rawValue: "Notes/Clients")))

        await vault.move(folder: FolderPath(rawValue: "Notes/Clients"), into: FolderPath(rawValue: "Tasks"))

        #expect(harness.navigator.source == .folder(FolderPath(rawValue: "Tasks/Clients")))
        #expect(vault.isExpanded(FolderPath(rawValue: "Tasks")))
        #expect(harness.toaster.text == "Moved Clients into Tasks")
        #expect(harness.toaster.actionTitle == "Undo")

        harness.toaster.performAction()

        try await waitUntil { harness.toaster.text == "Clients is back" }
        #expect(harness.navigator.source == .folder(FolderPath(rawValue: "Notes/Clients")))
    }

    @Test func aFolderThatCannotMoveSaysWhy() async {
        await vault.refresh()

        await vault.move(folder: FolderPath(rawValue: "Inbox"), into: FolderPath(rawValue: "Notes"))

        #expect(harness.activity.events.map(\.title) == ["Cannot move the folder"])
        #expect(harness.toaster.text == "Inbox keeps new and quick notes, so it stays at the top level. Choose another folder for quick notes first.")
    }

    @Test func moveAndIconAreSaved() async {
        await vault.refresh()

        await vault.move(SpaceName(rawValue: "Tasks"), by: -1)
        await vault.setIcon("star", for: SpaceName(rawValue: "Inbox"))

        #expect(harness.spies.config.config.spaces.prefix(2).map(\.folder.rawValue) == ["Tasks", "Inbox"])
        #expect(harness.spies.config.config.spaces[1].icon == "star")
        #expect(vault.canMove(SpaceName(rawValue: "Tasks"), by: -1) == false)
    }

    @Test func newProjectIsListedUnderProjectsAndShown() async {
        await vault.refresh()
        vault.startNewProject()

        #expect(vault.draftName == "New project")
        vault.draftName = "MyApp"
        let done = await vault.commitEdit()

        #expect(done)
        #expect(vault.projects.map(\.folder.rawValue) == ["MyApp"])
        #expect(vault.folderSpaces.contains { $0.folder.rawValue == "MyApp" } == false)
        #expect(harness.navigator.source == .space(SpaceName(rawValue: "MyApp")))
    }

    @Test func folderBecomesAProjectAndKeepsItsRepository() async {
        await vault.refresh()
        let inbox = SpaceName(rawValue: "Inbox")

        harness.spies.repositories.result = RepositoryInfo(root: "/dev/myapp-worktree", mainRoot: "/dev/myapp", remote: "git@gitlab.example.com:group/myapp.git")

        await vault.setProject(true, for: inbox)
        await vault.linkRepository(URL(fileURLWithPath: "/dev/myapp-worktree"), to: inbox)

        #expect(vault.isProject(inbox))
        #expect(vault.projects.first?.project?.repositories == ["/dev/myapp"])
        #expect(vault.projects.first?.project?.remote == "git@gitlab.example.com:group/myapp.git")
        #expect(harness.toaster.text == "Linked myapp-worktree and its remote")

        await vault.setProject(false, for: inbox)

        #expect(vault.isProject(inbox) == false)
    }

    @Test func newTaskInAProjectOpensItsFolderAndNote() async throws {
        await vault.refresh()
        await vault.setProject(true, for: SpaceName(rawValue: "Notes"))
        vault.startNewTask(in: SpaceName(rawValue: "Notes"))
        #expect(vault.editing == .newTask(SpaceName(rawValue: "Notes")))

        vault.draftName = "ABC-9 Crash on start"
        let done = await vault.commitEdit()

        #expect(done)
        #expect(harness.navigator.source == .folder(FolderPath(rawValue: "Notes/ABC-9 Crash on start")))
        let selected = try #require(harness.navigator.selectedNote)
        let note = try #require(try await harness.ports.index.summaries(space: nil).first { $0.id == selected })
        #expect(note.status == .active)
        #expect(harness.posted.contains(.indexUpdated))
    }

    @Test func importShowsTheNewProjectAndSaysWhatCameIn() async {
        harness.spies.files.importResult = FolderImport(notes: 1, files: 4)

        await vault.importProject(from: URL(fileURLWithPath: "/dev/myapp/.slate"))

        #expect(vault.projects.map(\.folder.rawValue) == ["myapp"])
        #expect(harness.navigator.source == .space(SpaceName(rawValue: "myapp")))
        #expect(harness.toaster.text == "Imported 1 note and 4 files into myapp")
        #expect(harness.posted.contains(.vaultRescanned))
    }

    @Test func moveStaysInsideFoldersOrProjects() async {
        await vault.refresh()
        await vault.setProject(true, for: SpaceName(rawValue: "Tasks"))
        await vault.setProject(true, for: SpaceName(rawValue: "Daily"))

        #expect(vault.canMove(SpaceName(rawValue: "Tasks"), by: -1) == false)
        #expect(vault.canMove(SpaceName(rawValue: "Notes"), by: -1))

        await vault.move(SpaceName(rawValue: "Notes"), by: -1)
        await vault.move(SpaceName(rawValue: "Tasks"), by: 1)

        #expect(vault.folderSpaces.map(\.folder.rawValue) == ["Notes", "Inbox", "Snippets", "Archive"])
        #expect(vault.projects.map(\.folder.rawValue) == ["Daily", "Tasks"])
    }

    @Test func spacesChangedEventRefreshes() async throws {
        _ = vault
        harness.spies.config.config = SpacesConfig(spaces: [Space(folder: SpaceName(rawValue: "Only"))])

        harness.events.post(.spacesChanged)

        try await waitUntil { vault.spaces.map(\.folder.rawValue) == ["Only"] }
    }

    @Test func aColourWrittenFromOutsideShowsAfterSpacesChanged() async throws {
        await vault.refresh()
        var outside = harness.spies.config.config
        outside.spaces[2].color = .green
        harness.spies.config.config = outside

        harness.events.post(.spacesChanged)

        try await waitUntil { vault.config.space(SpaceName(rawValue: "Notes"))?.color == .green }
    }

    @Test func aColourClickKeepsAColourWrittenFromOutside() async {
        await vault.refresh()
        var outside = harness.spies.config.config
        outside.spaces[2].color = .green
        harness.spies.config.config = outside

        await vault.setColor(.pink, for: SpaceName(rawValue: "Inbox"))

        #expect(harness.spies.config.config.space(SpaceName(rawValue: "Notes"))?.color == .green)
        #expect(harness.spies.config.config.space(SpaceName(rawValue: "Inbox"))?.color == .pink)
        #expect(vault.config.space(SpaceName(rawValue: "Notes"))?.color == .green)
    }

    @Test func anOrderClickKeepsAnIconWrittenFromOutside() async {
        await vault.refresh()
        var outside = harness.spies.config.config
        outside.spaces[0].icon = "star.fill"
        harness.spies.config.config = outside

        await vault.move(SpaceName(rawValue: "Tasks"), by: -1)

        #expect(harness.spies.config.config.spaces.prefix(2).map(\.folder.rawValue) == ["Tasks", "Inbox"])
        #expect(harness.spies.config.config.spaces[1].icon == "star.fill")
    }

    @Test func newFolderStartsWithAFreeNameAndCommitMakesIt() async {
        await vault.create(named: "New folder")

        vault.startNewFolder()
        #expect(vault.editing == .new)
        #expect(vault.draftName == "New folder 2")

        vault.draftName = "Recipes"
        #expect(await vault.commitEdit())

        #expect(vault.editing == nil)
        #expect(vault.spaces.last?.folder == SpaceName(rawValue: "Recipes"))
        #expect(harness.navigator.source == .space(SpaceName(rawValue: "Recipes")))
    }

    @Test func renameThroughTheFieldKeepsEditingOnAFailure() async {
        await vault.refresh()

        vault.startRename(SpaceName(rawValue: "Archive"))
        vault.draftName = "Inbox"
        let done = await vault.commitEdit()

        #expect(done == false)
        #expect(vault.editing == .rename(SpaceName(rawValue: "Archive")))
        #expect(harness.toaster.text == "Inbox already exists. Choose another name.")
    }

    @Test func colourIsSaved() async {
        await vault.refresh()

        await vault.setColor(.pink, for: SpaceName(rawValue: "Notes"))

        #expect(harness.spies.config.config.space(SpaceName(rawValue: "Notes"))?.color == .pink)
    }

    @Test func deleteAsksFirstThenMovesTheNotesAndOffersUndo() async throws {
        harness.seed("Snippets/A.md", id: "a")
        try await harness.index()
        await vault.refresh()
        harness.navigator.show(.space(SpaceName(rawValue: "Snippets")))

        vault.requestDelete(SpaceName(rawValue: "Snippets"))
        #expect(vault.confirmingDelete == FolderPath(rawValue: "Snippets"))
        await vault.confirmDelete(SpaceName(rawValue: "Snippets"))

        #expect(vault.confirmingDelete == nil)
        #expect(vault.spaces.contains { $0.folder == SpaceName(rawValue: "Snippets") } == false)
        #expect(harness.navigator.source == .space(SpaceName(rawValue: "Inbox")))
        #expect(harness.posted.contains(.noteMoved(from: VaultPath(rawValue: "Snippets/A.md"), to: VaultPath(rawValue: "Inbox/A.md"))))
        #expect(harness.toaster.text == "Deleted Snippets. 1 note moved to Inbox.")
        #expect(harness.toaster.actionTitle == "Undo")

        harness.toaster.performAction()

        try await waitUntil { vault.spaces.contains { $0.folder == SpaceName(rawValue: "Snippets") } }
        try await waitUntil { harness.spies.files.text(at: VaultPath(rawValue: "Snippets/A.md")) != nil }
        try await waitUntil { harness.navigator.source == .space(SpaceName(rawValue: "Snippets")) }
    }

    @Test func theQuickNoteFolderIsNotDeleted() async {
        await vault.refresh()

        await vault.confirmDelete(SpaceName(rawValue: "Inbox"))

        #expect(vault.spaces.contains { $0.folder == SpaceName(rawValue: "Inbox") })
        #expect(harness.activity.events.map(\.title) == ["Cannot delete the folder"])
    }

    @Test func aSubFolderIsMadeInsideItsParentAndShown() async {
        await vault.refresh()

        vault.startNewFolder(in: FolderPath(rawValue: "Notes"))
        #expect(vault.editing == .newInside(FolderPath(rawValue: "Notes")))
        #expect(vault.isExpanded(FolderPath(rawValue: "Notes")))
        vault.draftName = "Swift"
        #expect(await vault.commitEdit())

        #expect(vault.subfolders == [FolderPath(rawValue: "Notes/Swift")])
        #expect(harness.navigator.source == .folder(FolderPath(rawValue: "Notes/Swift")))
        #expect(harness.keyValues.strings(forKey: "sidebar.expanded") == ["Notes"])
    }

    @Test func renamingASubFolderFollowsTheShownFolder() async throws {
        harness.spies.files.seedFolder(FolderPath(rawValue: "Notes/Swift/Actors"))
        await vault.refresh()
        vault.setExpanded(FolderPath(rawValue: "Notes/Swift"), true)
        harness.navigator.show(.folder(FolderPath(rawValue: "Notes/Swift/Actors")))

        vault.startRename(folder: FolderPath(rawValue: "Notes/Swift"))
        vault.draftName = "Swift 6"
        #expect(await vault.commitEdit())

        #expect(harness.navigator.source == .folder(FolderPath(rawValue: "Notes/Swift 6/Actors")))
        #expect(vault.isExpanded(FolderPath(rawValue: "Notes/Swift 6")))
    }

    @Test func deletingASubFolderMovesItsNotesUpAndOffersUndo() async throws {
        harness.seed("Notes/Swift/A.md", id: "a")
        try await harness.index()
        await vault.refresh()
        harness.navigator.show(.folder(FolderPath(rawValue: "Notes/Swift")))

        vault.requestDelete(folder: FolderPath(rawValue: "Notes/Swift"))
        #expect(vault.confirmingDelete == FolderPath(rawValue: "Notes/Swift"))
        await vault.confirmDelete(folder: FolderPath(rawValue: "Notes/Swift"))

        #expect(vault.subfolders.isEmpty)
        #expect(harness.navigator.source == .space(SpaceName(rawValue: "Notes")))
        #expect(harness.toaster.text == "Deleted Swift. 1 note moved to Notes.")

        harness.toaster.performAction()

        try await waitUntil { harness.spies.files.text(at: VaultPath(rawValue: "Notes/Swift/A.md")) != nil }
        try await waitUntil { harness.navigator.source == .folder(FolderPath(rawValue: "Notes/Swift")) }
    }

    @Test func theSidebarRowsFollowTheFoldersAndWhatIsOpen() async {
        harness.spies.files.seedFolder(FolderPath(rawValue: "Tasks/Clients"))
        await vault.refresh()

        #expect(vault.folderRows.map(\.title) == ["Inbox", "Tasks", "Notes", "Daily", "Snippets", "Archive"])
        #expect(vault.folderRows[1].disclosure == .collapsed)

        vault.setExpanded(FolderPath(rawValue: "Tasks"), true)

        #expect(vault.folderRows.map(\.title) == ["Inbox", "Tasks", "Clients", "Notes", "Daily", "Snippets", "Archive"])
        #expect(vault.folderRows[2].level == 1)
        #expect(vault.projectRows.isEmpty)
    }

    @Test func aProjectMovesItsRowToTheProjects() async {
        await vault.refresh()

        await vault.setProject(true, for: SpaceName(rawValue: "Archive"))

        #expect(vault.projectRows.map(\.title) == ["Archive"])
        #expect(vault.projectRows.first?.isProject == true)
        #expect(vault.folderRows.map(\.title).contains("Archive") == false)
    }

    @Test func theSidebarRowsAreNotBuiltAgainWhenNothingTheyShowChanged() async {
        await vault.refresh()
        let changed = Mutex(false)
        withObservationTracking {
            _ = vault.folderRows
            _ = vault.projectRows
        } onChange: {
            changed.withLock { $0 = true }
        }

        harness.navigator.show(.space(SpaceName(rawValue: "Notes")))
        harness.navigator.select(NoteID(rawValue: "a"))
        vault.requestDelete(folder: FolderPath(rawValue: "Daily"))
        vault.cancelDelete()
        vault.startNewFolder()
        vault.cancelEdit()
        vault.setExpanded(FolderPath(rawValue: "Inbox"), false)
        vault.config = vault.config
        await vault.refresh()

        #expect(changed.withLock { $0 } == false)
    }
}
