import Foundation
import SlateTestSupport
import Testing
@testable import SlateDomain

@Suite struct ReadVaultTreeUseCaseTests {
    @Test func theTreeHoldsFoldersNotesFilesAndTheTrash() async throws {
        let (ports, spies) = Ports.spies()
        spies.files.seed(VaultPath(rawValue: "Notes/Clients/A.md"), NoteText.make(id: "a", title: "A", body: ""))
        spies.files.seed(VaultPath(rawValue: "Notes/B.md"), NoteText.make(id: "b", title: "B", body: ""))
        spies.files.seed(VaultPath(rawValue: "Notes/report.pdf"), "pdf")
        _ = try await UseCases(ports: ports).trash.execute(VaultPath(rawValue: "Notes/B.md"))

        let tree = try await UseCases(ports: ports).readTree.execute()

        #expect(tree.spaces == spies.config.config)
        #expect(tree.subfolders == [FolderPath(rawValue: "Notes/Clients")])
        #expect(tree.notes == [VaultPath(rawValue: "Notes/Clients/A.md")])
        #expect(tree.files == [VaultPath(rawValue: "Notes/report.pdf")])
        #expect(tree.trashed == [VaultPath(rawValue: "Notes/B.md")])
    }

    @Test func aPlanThatMovesNotesReadsTheMovedAndTheLinkingNotes() async throws {
        let (ports, spies) = Ports.spies()
        let moved = VaultPath(rawValue: "Notes/Plan.md")
        let reader = VaultPath(rawValue: "Inbox/Reader.md")
        spies.files.seed(moved, NoteText.make(id: "p", title: "Plan", body: "Text"))
        spies.files.seed(reader, NoteText.make(id: "r", title: "Reader", body: "[p](../Notes/Plan.md)"))
        spies.files.seed(VaultPath(rawValue: "Inbox/Other.md"), NoteText.make(id: "o", title: "Other", body: "Text"))
        _ = try await UseCases(ports: ports).reindex.execute(.all)

        let tree = try await UseCases(ports: ports).readTree.execute(for: VaultEditPlan(steps: [.noteMove(moved, to: FolderPath(rawValue: "Tasks"))]))

        #expect(Set(tree.noteTexts.keys) == [moved, reader])
    }

    @Test func aPlanWithoutMovesReadsNoText() async throws {
        let (ports, spies) = Ports.spies()
        spies.files.seed(VaultPath(rawValue: "Notes/Plan.md"), NoteText.make(id: "p", title: "Plan", body: "Text"))

        let tree = try await UseCases(ports: ports).readTree.execute(for: VaultEditPlan(steps: [.folderLook(FolderPath(rawValue: "Notes"), color: .red, icon: nil)]))

        #expect(tree.noteTexts.isEmpty)
    }
}
