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
}
