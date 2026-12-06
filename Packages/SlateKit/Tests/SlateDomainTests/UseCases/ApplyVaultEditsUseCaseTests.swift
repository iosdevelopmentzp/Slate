import Foundation
import SlateTestSupport
import Testing
@testable import SlateDomain

@Suite struct ApplyVaultEditsUseCaseTests {
    private let ports: Ports
    private let spies: PortSpies
    private let useCase: ApplyVaultEditsUseCase
    private let clients = FolderPath(rawValue: "Notes/Clients")
    private let note = VaultPath(rawValue: "Notes/Clients/A.md")

    init() {
        (ports, spies) = Ports.spies()
        useCase = UseCases(ports: ports).applyEdits
        spies.files.seed(note, NoteText.make(id: "a", title: "A", body: "Text\n"))
    }

    private var snapshots: [SpyHistoryRepository.Call] {
        spies.history.calls.filter { if case .snapshot = $0 { true } else { false } }
    }

    private var writes: [SpyVaultFileStore.Call] {
        spies.files.calls.filter { call in
            switch call {
            case .enumerate, .read: false
            default: true
            }
        }
    }

    @Test func theStepsRunInOrderBetweenTwoVersions() async throws {
        let report = try await useCase.execute(VaultEditPlan(steps: [
            .folderNew(FolderPath(rawValue: "Notes/Archive")),
            .folderMove(clients, into: FolderPath(rawValue: "Notes/Archive")),
            .folderLook(FolderPath(rawValue: "Notes"), color: .green, icon: nil),
        ]))

        #expect(report.ok)
        #expect(report.versions == .kept)
        #expect(report.steps.map(\.result) == [.done, .done, .done])
        #expect(writes == [
            .createFolder(FolderPath(rawValue: "Notes/Archive")),
            .moveFolder(from: clients, to: FolderPath(rawValue: "Notes/Archive/Clients")),
        ])
        #expect(spies.config.config.space(SpaceName(rawValue: "Notes"))?.color == .green)
        #expect(snapshots == [.snapshot(nil), .snapshot("slate: 3 changes")])
    }

    @Test func aRefusedCheckWritesNothing() async throws {
        let report = try await useCase.execute(VaultEditPlan(steps: [
            .folderNew(FolderPath(rawValue: "Notes/Archive")),
            .folderDelete(FolderPath(rawValue: "Inbox")),
        ]))

        #expect(report.ok == false)
        #expect(report.steps.map(\.result) == [.notRun, .refused])
        #expect(report.reason == VaultError.defaultFolder("Inbox").localizedDescription)
        #expect(writes.isEmpty)
        #expect(spies.history.calls.isEmpty)
        #expect(spies.config.calls.contains { if case .saveSpaces = $0 { true } else { false } } == false)
    }

    @Test func aDryRunWritesNothing() async throws {
        let report = try await useCase.execute(VaultEditPlan(.folderMove(clients, into: nil)), dryRun: true)

        #expect(report.ok)
        #expect(report.dryRun)
        #expect(report.steps.map(\.result) == [.wouldRun])
        #expect(report.steps.first?.to == "Clients")
        #expect(report.versions == nil)
        #expect(writes.isEmpty)
        #expect(spies.history.calls.isEmpty)
    }

    @Test func theRunStopsAtTheFirstStepThatFailsOnDisk() async throws {
        spies.files.writeError = .scripted("disk full")

        let report = try await useCase.execute(VaultEditPlan(steps: [
            .notePin(note, pinned: true),
            .folderNew(FolderPath(rawValue: "Notes/Archive")),
        ]))

        #expect(report.ok == false)
        #expect(report.steps.map(\.result) == [.refused, .notRun])
        #expect(report.steps.first?.reason != nil)
        #expect(spies.files.folderNames.contains(FolderPath(rawValue: "Notes/Archive")) == false)
        #expect(snapshots.count == 2)
    }

    @Test func versionsAreOffWhenHistoryIsOff() async throws {
        HistorySettings(isEnabled: false).save(to: ports.keyValues)

        let report = try await useCase.execute(VaultEditPlan(.folderNew(FolderPath(rawValue: "Notes/Archive"))))

        #expect(report.versions == .off)
        #expect(snapshots.isEmpty)
    }

    @Test func eachStepKindRunsThroughItsUseCase() async throws {
        spies.files.seed(VaultPath(rawValue: "Notes/report.pdf"), "pdf")
        spies.files.seed(VaultPath(rawValue: "Notes/B.md"), NoteText.make(id: "b", title: "B", body: ""))

        let report = try await useCase.execute(VaultEditPlan(steps: [
            .folderNew(FolderPath(rawValue: "Work")),
            .folderOrder(FolderPath(rawValue: "Work"), place: .first),
            .noteMove(note, to: FolderPath(rawValue: "Work")),
            .noteRename(VaultPath(rawValue: "Work/A.md"), title: "Alpha"),
            .notePin(VaultPath(rawValue: "Work/Alpha.md"), pinned: true),
            .noteTrash(VaultPath(rawValue: "Notes/B.md")),
            .noteRestore(VaultPath(rawValue: "Notes/B.md")),
            .fileRename(VaultPath(rawValue: "Notes/report.pdf"), name: "summary"),
            .fileMove(VaultPath(rawValue: "Notes/summary.pdf"), to: FolderPath(rawValue: "Work")),
            .fileTrash(VaultPath(rawValue: "Work/summary.pdf")),
            .folderRename(clients, name: "People"),
            .folderDelete(FolderPath(rawValue: "Notes/People")),
        ]))

        #expect(report.ok, "\(report.reason ?? "")")
        #expect(spies.config.config.spaces.first?.folder == SpaceName(rawValue: "Work"))
        #expect(spies.files.paths == [VaultPath(rawValue: "Work/Alpha.md"), VaultPath(rawValue: "Notes/B.md")])
        #expect(spies.files.text(at: VaultPath(rawValue: "Work/Alpha.md"))?.contains("pinned: true") == true)
        #expect(spies.files.calls.contains(.trashFile(VaultPath(rawValue: "Work/summary.pdf"))))
        #expect(spies.files.calls.contains(.removeFolder(FolderPath(rawValue: "Notes/People"))))
    }

    @Test func aDoneRenameListsTheNotesWhoseLinksChanged() async throws {
        let index = VaultPath(rawValue: "Notes/Index.md")
        spies.files.seed(index, NoteText.make(id: "i", title: "Index", body: "See [[A]]."))
        _ = try await UseCases(ports: ports).reindex.execute(.all)

        let report = try await useCase.execute(VaultEditPlan(.noteRename(note, title: "Alpha")))

        #expect(report.ok, "\(report.reason ?? "")")
        #expect(report.steps.first?.linksChanged == [index])
        #expect(spies.files.text(at: index)?.contains("[[Alpha]]") == true)
    }

    @Test func theDryRunAndTheDoneStepListTheNotesWhoseLinksChange() async throws {
        let reader = VaultPath(rawValue: "Tasks/Reader.md")
        spies.files.seed(reader, NoteText.make(id: "r", title: "Reader", body: "[a](../Notes/Clients/A.md)\n"))
        _ = try await UseCases(ports: ports).reindex.execute(.all)
        let plan = VaultEditPlan(steps: [.noteMove(note, to: FolderPath(rawValue: "Tasks"))])

        let dryRun = try await useCase.execute(plan, dryRun: true)
        #expect(dryRun.steps.first?.linksChanged == [reader])
        #expect(spies.files.text(at: reader)?.contains("[a](../Notes/Clients/A.md)") == true)

        let done = try await useCase.execute(plan)
        #expect(done.steps.first?.linksChanged == [reader])
        #expect(spies.files.text(at: reader)?.contains("[a](A.md)") == true)
    }

    @Test func anAppliedPlanIsKeptWithItsReverseSteps() async throws {
        let archive = FolderPath(rawValue: "Notes/Archive")
        let report = try await useCase.execute(VaultEditPlan(steps: [
            .folderNew(FolderPath(rawValue: "Notes/Archive/2026")),
            .folderMove(clients, into: FolderPath(rawValue: "Notes/Archive/2026")),
            .folderLook(FolderPath(rawValue: "Notes"), color: .green, icon: "star.fill"),
        ]))

        let kept = try #require(spies.appliedPlans.kept.last)
        #expect(report.undo == "20270115-110000")
        #expect(kept.id == report.undo)
        #expect(kept.done.count == 3)
        #expect(kept.reverse == [
            .folderLook(FolderPath(rawValue: "Notes"), color: .blue, icon: "note.text"),
            .folderMove(FolderPath(rawValue: "Notes/Archive/2026/Clients"), into: FolderPath(rawValue: "Notes")),
            .folderDelete(archive),
        ])
    }

    @Test func eachStepKindHasItsReverse() async throws {
        spies.files.seed(VaultPath(rawValue: "Notes/report.pdf"), "pdf")
        spies.files.seed(VaultPath(rawValue: "Notes/B.md"), NoteText.make(id: "b", title: "B", body: ""))

        let report = try await useCase.execute(VaultEditPlan(steps: [
            .folderNew(FolderPath(rawValue: "Work")),
            .folderOrder(FolderPath(rawValue: "Work"), place: .first),
            .noteMove(note, to: FolderPath(rawValue: "Work")),
            .noteRename(VaultPath(rawValue: "Work/A.md"), title: "Alpha"),
            .notePin(VaultPath(rawValue: "Work/Alpha.md"), pinned: true),
            .noteTrash(VaultPath(rawValue: "Notes/B.md")),
            .noteRestore(VaultPath(rawValue: "Notes/B.md")),
            .fileRename(VaultPath(rawValue: "Notes/report.pdf"), name: "summary"),
            .fileMove(VaultPath(rawValue: "Notes/summary.pdf"), to: FolderPath(rawValue: "Work")),
            .fileTrash(VaultPath(rawValue: "Work/summary.pdf")),
            .folderRename(clients, name: "People"),
            .folderDelete(FolderPath(rawValue: "Notes/People")),
        ]))

        #expect(report.ok, "\(report.reason ?? "")")
        #expect(report.steps[9].warning == VaultEditError.trashedFileStays.localizedDescription)
        #expect(spies.appliedPlans.kept.last?.reverse == [
            .folderNew(FolderPath(rawValue: "Notes/People")),
            .folderRename(FolderPath(rawValue: "Notes/People"), name: "Clients"),
            .fileMove(VaultPath(rawValue: "Work/summary.pdf"), to: FolderPath(rawValue: "Notes")),
            .fileRename(VaultPath(rawValue: "Notes/summary.pdf"), name: "report.pdf"),
            .noteTrash(VaultPath(rawValue: "Notes/B.md")),
            .noteRestore(VaultPath(rawValue: "Notes/B.md")),
            .notePin(VaultPath(rawValue: "Work/Alpha.md"), pinned: false),
            .noteRename(VaultPath(rawValue: "Work/Alpha.md"), title: "A"),
            .noteMove(VaultPath(rawValue: "Work/A.md"), to: clients),
            .folderOrder(FolderPath(rawValue: "Work"), place: .last),
            .folderDelete(FolderPath(rawValue: "Work")),
        ])
    }

    @Test func theReverseOfARenameAndAPinComesFromTheNote() async throws {
        spies.files.seed(note, NoteText.make(id: "a", title: "First title", pinned: true, body: "Text\n"))

        _ = try await useCase.execute(VaultEditPlan(steps: [.notePin(note, pinned: false), .noteRename(note, title: "Alpha")]))

        #expect(spies.appliedPlans.kept.last?.reverse == [
            .noteRename(VaultPath(rawValue: "Notes/Clients/Alpha.md"), title: "First title"),
            .notePin(note, pinned: true),
        ])
    }

    @Test func aDeletedTopLevelFolderComesBackWithItsSubFoldersLookAndNotes() async throws {
        spies.files.seed(VaultPath(rawValue: "Tasks/T.md"), NoteText.make(id: "t", title: "T", body: ""))
        spies.files.seed(VaultPath(rawValue: "Tasks/Sub/S.md"), NoteText.make(id: "s", title: "S", body: ""))
        spies.files.seed(VaultPath(rawValue: "Tasks/log.txt"), "log")

        let report = try await useCase.execute(VaultEditPlan(.folderDelete(FolderPath(rawValue: "Tasks"))))

        #expect(report.steps.first?.warning == VaultEditError.trashedFilesStay(1).localizedDescription)
        #expect(spies.appliedPlans.kept.last?.reverse == [
            .folderNew(FolderPath(rawValue: "Tasks")),
            .folderNew(FolderPath(rawValue: "Tasks/Sub")),
            .folderLook(FolderPath(rawValue: "Tasks"), color: .blue, icon: "checkmark.circle"),
            .folderOrder(FolderPath(rawValue: "Tasks"), place: .before(SpaceName(rawValue: "Notes"))),
            .noteMove(VaultPath(rawValue: "Inbox/S.md"), to: FolderPath(rawValue: "Tasks/Sub")),
            .noteMove(VaultPath(rawValue: "Inbox/T.md"), to: FolderPath(rawValue: "Tasks")),
        ])
    }

    @Test func aDryRunOrARefusedPlanIsNotKept() async throws {
        _ = try await useCase.execute(VaultEditPlan(.folderMove(clients, into: nil)), dryRun: true)
        _ = try await useCase.execute(VaultEditPlan(.folderDelete(FolderPath(rawValue: "Inbox"))))

        #expect(spies.appliedPlans.kept.isEmpty)
    }
}
