import Foundation
import SlateTestSupport
import Testing
@testable import SlateDomain

@Suite struct UndoPlanUseCaseTests {
    private let ports: Ports
    private let spies: PortSpies
    private let useCases: UseCases
    private let clients = FolderPath(rawValue: "Notes/Clients")
    private let note = VaultPath(rawValue: "Notes/Clients/A.md")

    init() {
        (ports, spies) = Ports.spies()
        useCases = UseCases(ports: ports)
        spies.files.seed(note, NoteText.make(id: "a", title: "A", body: "Text\n"))
        spies.files.seed(VaultPath(rawValue: "Tasks/T.md"), NoteText.make(id: "t", title: "T", body: "See [the client](../Notes/Clients/A.md).\n"))
    }

    private var spaces: [Space] {
        spies.config.config.spaces
    }

    @Test func undoPutsTheWholePlanBack() async throws {
        let paths = spies.files.paths
        let before = spaces
        _ = try await useCases.reindex.execute(.all)
        let applied = try await useCases.applyEdits.execute(VaultEditPlan(steps: [
            .folderNew(FolderPath(rawValue: "Work/Archive")),
            .folderMove(clients, into: FolderPath(rawValue: "Work/Archive")),
            .folderLook(FolderPath(rawValue: "Notes"), color: .green, icon: "star.fill"),
            .folderOrder(FolderPath(rawValue: "Archive"), place: .first),
            .noteRename(VaultPath(rawValue: "Work/Archive/Clients/A.md"), title: "Alpha"),
        ]))
        #expect(applied.ok, "\(applied.reason ?? "")")
        #expect(spies.files.text(at: VaultPath(rawValue: "Tasks/T.md"))?.contains("../Work/Archive/Clients/Alpha.md") == true)

        let report = try await useCases.undoPlan.execute(nil)

        #expect(report.ok, "\(report.reason ?? "")")
        #expect(report.undone == applied.undo)
        #expect(report.steps.allSatisfy { $0.result == .done })
        #expect(spies.files.paths == paths)
        #expect(spaces.map(\.folder) == before.map(\.folder))
        #expect(spaces.map(\.color) == before.map(\.color))
        #expect(spaces.map(\.icon) == before.map(\.icon))
        #expect(spies.files.folderNames.contains(FolderPath(rawValue: "Work")) == false)
        #expect(spies.files.text(at: VaultPath(rawValue: "Tasks/T.md"))?.contains("../Notes/Clients/A.md") == true)
        #expect(spies.appliedPlans.kept.isEmpty)
    }

    @Test func aDeletedFolderComesBackWithItsNotesAndLook() async throws {
        spies.files.seed(VaultPath(rawValue: "Tasks/Sub/S.md"), NoteText.make(id: "s", title: "S", body: ""))
        let paths = spies.files.paths
        let before = spaces
        _ = try await useCases.applyEdits.execute(VaultEditPlan(.folderDelete(FolderPath(rawValue: "Tasks"))))
        #expect(spaces.contains { $0.folder == SpaceName(rawValue: "Tasks") } == false)

        let report = try await useCases.undoPlan.execute(nil)

        #expect(report.ok, "\(report.reason ?? "")")
        #expect(spies.files.paths == paths)
        #expect(spaces.map(\.folder) == before.map(\.folder))
        #expect(spaces.first { $0.folder == SpaceName(rawValue: "Tasks") }?.icon == "checkmark.circle")
    }

    @Test func aStepWhoseItemMovedSinceIsSkippedAndReported() async throws {
        _ = try await useCases.applyEdits.execute(VaultEditPlan(steps: [
            .folderLook(FolderPath(rawValue: "Notes"), color: .green, icon: nil),
            .noteMove(note, to: FolderPath(rawValue: "Tasks")),
        ]))
        _ = try await useCases.move.execute(VaultPath(rawValue: "Tasks/A.md"), toFolder: FolderPath(rawValue: "Archive"))

        let report = try await useCases.undoPlan.execute(nil)

        #expect(report.ok)
        #expect(report.steps.map(\.result) == [.skipped, .done])
        #expect(report.steps.first?.reason == VaultEditError.noNote("Tasks/A.md").localizedDescription)
        #expect(spies.files.paths.contains(VaultPath(rawValue: "Archive/A.md")))
        #expect(spaces.first { $0.folder == SpaceName(rawValue: "Notes") }?.color == .blue)
    }

    @Test func aFolderThePlanMadeStaysWhenItHoldsANoteNow() async throws {
        _ = try await useCases.applyEdits.execute(VaultEditPlan(.folderNew(FolderPath(rawValue: "Notes/Archive"))))
        spies.files.seed(VaultPath(rawValue: "Notes/Archive/New.md"), NoteText.make(id: "n", title: "New", body: ""))

        let report = try await useCases.undoPlan.execute(nil)

        #expect(report.steps.map(\.result) == [.skipped])
        #expect(report.steps.first?.reason == VaultEditError.notEmpty("Notes/Archive").localizedDescription)
        #expect(spies.files.paths.contains(VaultPath(rawValue: "Notes/Archive/New.md")))
    }

    @Test func aDryRunChangesNothingAndKeepsThePlan() async throws {
        _ = try await useCases.applyEdits.execute(VaultEditPlan(.noteMove(note, to: FolderPath(rawValue: "Tasks"))))
        let paths = spies.files.paths

        let report = try await useCases.undoPlan.execute(nil, dryRun: true)

        #expect(report.dryRun)
        #expect(report.steps.allSatisfy { $0.result == .wouldRun })
        #expect(report.steps.last?.from == "Tasks/A.md")
        #expect(spies.files.paths == paths)
        #expect(spies.appliedPlans.kept.count == 1)
    }

    @Test func undoTakesAnIdAndNamesTheKeptOnes() async throws {
        let first = try await useCases.applyEdits.execute(VaultEditPlan(.folderLook(FolderPath(rawValue: "Notes"), color: .green, icon: nil)))
        let second = try await useCases.applyEdits.execute(VaultEditPlan(.folderLook(FolderPath(rawValue: "Tasks"), color: .red, icon: nil)))
        #expect(first.undo == "20270115-110000")
        #expect(second.undo == "20270115-110000-2")

        let report = try await useCases.undoPlan.execute(first.undo)

        #expect(report.undone == first.undo)
        #expect(spaces.first { $0.folder == SpaceName(rawValue: "Notes") }?.color == .blue)
        #expect(spaces.first { $0.folder == SpaceName(rawValue: "Tasks") }?.color == .red)
        await #expect(throws: PlanError.noPlan("nope", kept: [second.undo ?? ""])) { try await useCases.undoPlan.execute("nope") }
    }

    @Test func withoutAnAppliedPlanThereIsNothingToUndo() async {
        await #expect(throws: PlanError.nothingToUndo) { try await useCases.undoPlan.execute(nil) }
    }

    @Test func theLogKeepsTheLastTwentyPlans() async throws {
        for number in 0..<25 {
            let color: SpaceColor = number.isMultiple(of: 2) ? .green : .red
            _ = try await useCases.applyEdits.execute(VaultEditPlan(.folderLook(FolderPath(rawValue: "Notes"), color: color, icon: nil)))
        }

        #expect(spies.appliedPlans.kept.count == 20)
        #expect(Set(spies.appliedPlans.kept.map(\.id)).count == 20)
        #expect(spies.appliedPlans.kept.last?.id == "20270115-110000-25")
    }
}
