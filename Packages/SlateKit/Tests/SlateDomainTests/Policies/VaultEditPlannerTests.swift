import Foundation
import Testing
@testable import SlateDomain

@Suite struct VaultEditPlannerTests {
    private static func folder(_ raw: String) -> FolderPath {
        FolderPath(rawValue: raw)
    }

    private static func path(_ raw: String) -> VaultPath {
        VaultPath(rawValue: raw)
    }

    private let tree = VaultTree(
        spaces: SpacesConfig(
            spaces: [
                Space(folder: SpaceName(rawValue: "Drafts")),
                Space(folder: SpaceName(rawValue: "Work"), icon: "briefcase.fill", color: .green),
                Space(folder: SpaceName(rawValue: "Daily")),
                Space(folder: SpaceName(rawValue: "App"), project: ProjectInfo()),
            ],
            captureSpace: SpaceName(rawValue: "Drafts")
        ),
        subfolders: [folder("Work/Clients"), folder("Work/Clients/Old")],
        notes: [path("Drafts/Idea.md"), path("Drafts/plan.md"), path("Work/Plan.md"), path("Work/Clients/A.md"), path("Work/Clients/Old/B.md")],
        files: [path("Work/Clients/report.pdf")],
        trashed: [path("Drafts/Gone.md")]
    )

    private func preview(_ steps: VaultEdit...) -> VaultEditPreview {
        VaultEditPlanner.preview(VaultEditPlan(steps: steps), tree: tree)
    }

    private func refusal(_ step: VaultEdit) -> String? {
        preview(step).steps.first?.refusal
    }

    @Test func aNewFolderMakesItsMissingParentsToo() throws {
        let result = preview(.folderNew(Self.folder("Archive/2026")))

        #expect(result.canRun)
        #expect(result.steps.first?.from == "Archive/2026")
        #expect(result.tree.spaces.space(SpaceName(rawValue: "Archive")) != nil)
        #expect(result.tree.subfolders.contains(Self.folder("Archive/2026")))
    }

    @Test func aNewFolderInAnExistingFolderTakesItsName() {
        let result = preview(.folderNew(Self.folder("work/clients/New")))

        #expect(result.steps.first?.edit == .folderNew(Self.folder("Work/Clients/New")))
    }

    @Test func aFolderThatExistsIsRefusedWithoutRegardToCase() {
        #expect(refusal(.folderNew(Self.folder("work/clients"))) == "The folder Work/Clients already exists.")
    }

    @Test func aFolderNameStartingWithAnUnderscoreIsRefused() {
        #expect(refusal(.folderNew(Self.folder("_Hidden"))) == VaultError.invalidName("_Hidden").localizedDescription)
    }

    @Test func aRenamedTopLevelFolderKeepsItsLookAndTakesItsNotes() throws {
        let result = preview(.folderRename(Self.folder("Work"), name: "Office"))

        let step = try #require(result.steps.first)
        #expect(step.to == "Office")
        #expect(step.notes == 3)
        #expect(step.files == 1)
        #expect(result.tree.spaces.space(SpaceName(rawValue: "Office"))?.color == .green)
        #expect(result.tree.notes.contains(Self.path("Office/Clients/Old/B.md")))
        #expect(result.tree.subfolders.contains(Self.folder("Office/Clients")))
    }

    @Test func aRenameOfTheDefaultFolderMovesTheDefault() {
        let result = preview(.folderRename(Self.folder("Drafts"), name: "Inbox"))

        #expect(result.tree.defaultFolder == SpaceName(rawValue: "Inbox"))
    }

    @Test func aRenameToATakenNameIsRefusedWithoutRegardToCase() {
        #expect(refusal(.folderRename(Self.folder("Daily"), name: "work")) == "The top level already has work. Choose another name.")
    }

    @Test func aTopLevelFolderMovesIntoAFolder() throws {
        let result = preview(.folderMove(Self.folder("Daily"), into: Self.folder("Work")))

        #expect(result.steps.first?.to == "Work/Daily")
        #expect(result.tree.spaces.space(SpaceName(rawValue: "Daily")) == nil)
        #expect(result.tree.subfolders.contains(Self.folder("Work/Daily")))
    }

    @Test func aSubFolderMovesToTheTopLevel() {
        let result = preview(.folderMove(Self.folder("Work/Clients"), into: nil))

        #expect(result.steps.first?.to == "Clients")
        #expect(result.tree.spaces.space(SpaceName(rawValue: "Clients")) != nil)
        #expect(result.tree.subfolders.contains(Self.folder("Clients/Old")))
        #expect(result.tree.notes.contains(Self.path("Clients/A.md")))
    }

    @Test func protectedMovesAreRefusedWithTheirSentence() {
        #expect(refusal(.folderMove(Self.folder("Drafts"), into: Self.folder("Work"))) == VaultError.defaultFolderMove("Drafts").localizedDescription)
        #expect(refusal(.folderMove(Self.folder("App"), into: Self.folder("Work"))) == VaultError.projectMove("App").localizedDescription)
        #expect(refusal(.folderMove(Self.folder("Work"), into: Self.folder("Work/Clients"))) == "Work cannot move into itself or into one of its sub-folders.")
        #expect(refusal(.folderMove(Self.folder("Work/Clients"), into: Self.folder("Work"))) == "Work/Clients is already there, so nothing moves.")
        #expect(refusal(.folderMove(Self.folder("Nowhere"), into: nil)) == "There is no folder Nowhere. See the folders with slate folder list.")
    }

    @Test func aDeletedSubFolderGivesItsNotesToTheParent() throws {
        let result = preview(.folderDelete(Self.folder("Work/Clients")))

        let step = try #require(result.steps.first)
        #expect(step.to == "Work")
        #expect(step.notes == 2)
        #expect(step.files == 1)
        #expect(Set(result.tree.notes) == [Self.path("Drafts/Idea.md"), Self.path("Drafts/plan.md"), Self.path("Work/Plan.md"), Self.path("Work/A.md"), Self.path("Work/B.md")])
        #expect(result.tree.files.isEmpty)
        #expect(result.tree.subfolders.isEmpty)
    }

    @Test func aDeletedTopLevelFolderGivesItsNotesToTheDefaultFolderWithFreeNames() {
        let result = preview(.folderDelete(Self.folder("Work")))

        #expect(result.steps.first?.to == "Drafts")
        #expect(result.tree.notes.contains(Self.path("Drafts/Plan 2.md")))
        #expect(result.tree.spaces.space(SpaceName(rawValue: "Work")) == nil)
    }

    @Test func theDefaultFolderCannotBeDeleted() {
        #expect(refusal(.folderDelete(Self.folder("Drafts"))) == VaultError.defaultFolder("Drafts").localizedDescription)
    }

    @Test func onlyATopLevelFolderHasALook() {
        #expect(refusal(.folderLook(Self.folder("Work/Clients"), color: .red, icon: nil))?.hasPrefix("Only top-level folders") == true)
        #expect(refusal(.folderLook(Self.folder("Work"), color: nil, icon: nil)) == "Pass a colour, an icon or both.")
        #expect(refusal(.folderLook(Self.folder("Work"), color: nil, icon: "rocket"))?.hasPrefix("rocket is not an icon of Slate.") == true)
    }

    @Test func aLookChangesTheColourAndTheIcon() throws {
        let result = preview(.folderLook(Self.folder("work"), color: .pink, icon: SpaceIcon.star.symbol))

        let space = try #require(result.tree.spaces.space(SpaceName(rawValue: "Work")))
        #expect(space.color == .pink)
        #expect(space.icon == "star.fill")
        #expect(result.steps.first?.edit == .folderLook(Self.folder("Work"), color: .pink, icon: "star.fill"))
    }

    @Test func anOrderStaysInsideItsGroup() {
        let first = preview(.folderOrder(Self.folder("Daily"), place: .first))

        #expect(first.tree.spaces.spaces.map(\.folder.rawValue) == ["Daily", "Drafts", "Work", "App"])
        #expect(first.steps.first?.to == "place 1")
        #expect(refusal(.folderOrder(Self.folder("Work"), place: .before(SpaceName(rawValue: "App"))))?.hasPrefix("Work and App are in different groups") == true)
        #expect(refusal(.folderOrder(Self.folder("Work"), place: .after(SpaceName(rawValue: "work")))) == "Work cannot be placed next to itself.")
    }

    @Test func aLaterStepSeesTheResultOfAnEarlierOne() {
        let result = preview(
            .folderNew(Self.folder("Archive")),
            .folderMove(Self.folder("Work/Clients"), into: Self.folder("Archive")),
            .noteMove(Self.path("Archive/Clients/A.md"), to: Self.folder("Drafts")),
            .folderLook(Self.folder("Archive"), color: .teal, icon: nil)
        )

        #expect(result.canRun)
        #expect(result.steps.map(\.to) == [nil, "Archive/Clients", "Drafts/A.md", "colour teal"])
    }

    @Test func aRefusedStepChangesNothingAndTheNextStepsAreStillChecked() {
        let result = preview(.folderDelete(Self.folder("Drafts")), .folderNew(Self.folder("Drafts/Sub")))

        #expect(result.canRun == false)
        #expect(result.steps.map(\.canRun) == [false, true])
        #expect(result.tree.subfolders.contains(Self.folder("Drafts/Sub")))
    }

    @Test func aMovedNoteGetsAFreeNameWithoutRegardToCase() {
        let result = preview(.noteMove(Self.path("Work/Plan.md"), to: Self.folder("drafts")))

        #expect(result.steps.first?.to == "Drafts/Plan 2.md")
        #expect(refusal(.noteMove(Self.path("Work/Plan.md"), to: Self.folder("Work"))) == "Work/Plan.md is already there, so nothing moves.")
        #expect(refusal(.noteMove(Self.path("Work/None.md"), to: Self.folder("Work"))) == "There is no note Work/None.md.")
    }

    @Test func aRenamedNoteChangesItsFileName() {
        #expect(preview(.noteRename(Self.path("Drafts/Idea.md"), title: "Plan")).steps.first?.to == "Drafts/Plan 2.md")
        #expect(preview(.noteRename(Self.path("Drafts/Idea.md"), title: "idea")).steps.first?.to == "Drafts/Idea.md")
        #expect(refusal(.noteRename(Self.path("Drafts/Idea.md"), title: " ")) == "A title cannot be empty.")
    }

    @Test func aTrashedNoteCanBeRestoredInTheSamePlan() {
        let result = preview(.noteTrash(Self.path("Work/Plan.md")), .noteRestore(Self.path("Work/Plan.md")), .noteRestore(Self.path("Drafts/Gone.md")))

        #expect(result.canRun)
        #expect(result.tree.notes.contains(Self.path("Work/Plan.md")))
        #expect(result.tree.notes.contains(Self.path("Drafts/Gone.md")))
        #expect(refusal(.noteRestore(Self.path("Drafts/Never.md"))) == "No note in the Trash was at Drafts/Never.md.")
    }

    @Test func aPinChangesNoPath() {
        #expect(preview(.notePin(Self.path("work/plan.md"), pinned: true)).steps.first?.edit == .notePin(Self.path("Work/Plan.md"), pinned: true))
    }

    @Test func aFileMovesAndKeepsItsExtensionOnARename() {
        #expect(preview(.fileMove(Self.path("Work/Clients/report.pdf"), to: Self.folder("Work"))).steps.first?.to == "Work/report.pdf")
        #expect(preview(.fileRename(Self.path("Work/Clients/report.pdf"), name: "summary")).steps.first?.to == "Work/Clients/summary.pdf")
        #expect(refusal(.fileRename(Self.path("Work/Clients/report.pdf"), name: "notes.md"))?.hasPrefix("notes.md would be a note.") == true)
        #expect(refusal(.fileTrash(Self.path("Work/Plan.md"))) == "Work/Plan.md is a note. Use the note commands for notes.")
        #expect(preview(.fileTrash(Self.path("Work/Clients/report.pdf"))).tree.files.isEmpty)
    }

    @Test func aFileCannotTakeATakenNameWithoutRegardToCase() {
        var crowded = tree
        crowded.files.append(Self.path("Work/Report.PDF"))

        let result = VaultEditPlanner.preview(VaultEditPlan(.fileMove(Self.path("Work/Clients/report.pdf"), to: Self.folder("Work"))), tree: crowded)

        #expect(result.steps.first?.refusal == "Work already has report.pdf. Choose another name.")
    }

    private func previewWithTexts(_ steps: VaultEdit...) -> VaultEditPreview {
        var withTexts = tree
        withTexts.noteTexts = [
            Self.path("Drafts/Idea.md"): "See [plan](../Work/Plan.md) and [[Work/A]].",
            Self.path("Work/Plan.md"): "Client [a](Clients/A.md).",
            Self.path("Work/Clients/A.md"): "Nothing.",
        ]
        return VaultEditPlanner.preview(VaultEditPlan(steps: steps), tree: withTexts)
    }

    @Test func aNoteMoveListsTheNotesWhoseLinksChange() {
        let result = previewWithTexts(.noteMove(Self.path("Work/Plan.md"), to: Self.folder("Drafts")))

        #expect(result.steps[0].linksChanged == [Self.path("Drafts/Idea.md"), Self.path("Drafts/Plan 2.md")])
        #expect(result.tree.noteTexts[Self.path("Drafts/Plan 2.md")] == "Client [a](../Work/Clients/A.md).")
    }

    @Test func aFolderMoveListsLinksIntoTheFolder() {
        let result = previewWithTexts(.folderMove(Self.folder("Work/Clients"), into: nil))

        #expect(result.steps[0].linksChanged == [Self.path("Drafts/Idea.md"), Self.path("Work/Plan.md")])
    }

    @Test func aRenameListsWikilinksAndMarkdownLinks() {
        let result = previewWithTexts(.noteRename(Self.path("Work/Clients/A.md"), title: "Acme"))

        #expect(result.steps[0].linksChanged == [Self.path("Drafts/Idea.md"), Self.path("Work/Plan.md")])
        #expect(result.tree.noteTexts[Self.path("Drafts/Idea.md")] == "See [plan](../Work/Plan.md) and [[Work/Acme]].")
    }

    @Test func aLaterStepSeesTheLinksOfAnEarlierOne() {
        let result = previewWithTexts(
            .noteMove(Self.path("Work/Plan.md"), to: Self.folder("Work/Clients")),
            .noteMove(Self.path("Work/Clients/Plan.md"), to: Self.folder("Work"))
        )

        #expect(result.steps[1].linksChanged == [Self.path("Drafts/Idea.md"), Self.path("Work/Plan.md")])
        #expect(result.tree.noteTexts[Self.path("Drafts/Idea.md")] == "See [plan](../Work/Plan.md) and [[Work/A]].")
        #expect(result.tree.noteTexts[Self.path("Work/Plan.md")] == "Client [a](Clients/A.md).")
    }

    @Test func aDeletedFolderListsTheLinksToItsNotes() {
        let result = previewWithTexts(.folderDelete(Self.folder("Work/Clients")))

        #expect(result.steps[0].linksChanged == [Self.path("Work/Plan.md")])
    }

    @Test func aMoveWithoutTextsListsNothing() {
        #expect(preview(.noteMove(Self.path("Work/Plan.md"), to: Self.folder("Drafts"))).steps[0].linksChanged.isEmpty)
    }

    @Test func movedNotesComeFromNoteAndFolderSteps() {
        let plan = VaultEditPlan(steps: [.folderMove(Self.folder("Work/Clients"), into: nil), .noteRename(Self.path("drafts/idea.md"), title: "X"), .folderLook(Self.folder("Work"), color: .red, icon: nil)])

        #expect(VaultEditPlanner.movedNotes(by: plan, in: tree) == [Self.path("Work/Clients/A.md"), Self.path("Work/Clients/Old/B.md"), Self.path("Drafts/Idea.md")])
    }

    @Test func undoingMakesTheFolderAMoveBackNeedsAndTakesAnyIcon() {
        let result = VaultEditPlanner.preview(
            VaultEditPlan(steps: [
                .noteMove(Self.path("Drafts/Idea.md"), to: Self.folder("Work/Gone")),
                .folderLook(Self.folder("Work"), color: nil, icon: "tray"),
            ]),
            tree: tree,
            undoing: true
        )

        #expect(result.steps.map(\.edit.kind) == ["folder.new", "note.move", "folder.look"])
        #expect(result.canRun)
        #expect(refusal(.folderLook(Self.folder("Work"), color: nil, icon: "tray")) == VaultEditError.unknownIcon("tray").localizedDescription)
    }

    @Test func undoingDeletesAFolderOnlyWhenItIsEmpty() {
        let result = VaultEditPlanner.preview(VaultEditPlan(.folderDelete(Self.folder("Work/Clients"))), tree: tree, undoing: true)

        #expect(result.steps.first?.refusal == VaultEditError.notEmpty("Work/Clients").localizedDescription)
    }

    @Test func aMoveOfATopLevelFolderIntoAnotherGivesItsLookBack() {
        let step = preview(.folderMove(Self.folder("Work"), into: Self.folder("Drafts"))).steps.first

        #expect(step?.reverse == [
            .folderMove(Self.folder("Drafts/Work"), into: nil),
            .folderLook(Self.folder("Work"), color: .green, icon: "briefcase.fill"),
            .folderOrder(Self.folder("Work"), place: .before(SpaceName(rawValue: "Daily"))),
        ])
    }

    @Test func aDeletedProjectWarnsThatItsSettingsStay() {
        #expect(preview(.folderDelete(Self.folder("App"))).steps.first?.warning == VaultEditError.projectStays.localizedDescription)
    }
}
