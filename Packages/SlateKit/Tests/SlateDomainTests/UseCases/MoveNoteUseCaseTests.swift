import Foundation
import SlateTestSupport
import Testing
@testable import SlateDomain

@Suite struct MoveNoteUseCaseTests {
    private let ports: Ports
    private let spies: PortSpies

    init() {
        (ports, spies) = Ports.spies()
    }

    @Test func movesToDepthOneOfTheTargetWithAUniqueStem() async throws {
        let source = VaultPath(rawValue: "Notes/Swift/Actors.md")
        spies.files.seed(source, NoteText.make(id: "a", title: "Actors", body: ""))
        spies.files.seed(VaultPath(rawValue: "Archive/Actors.md"), "x")

        let target = try await UseCases(ports: ports).move.execute(source, to: SpaceName(rawValue: "Archive"))

        #expect(target == VaultPath(rawValue: "Archive/Actors 2.md"))
        #expect(spies.index.calls == [.remove(source), .upsert(target)])
    }

    @Test func noteAlreadyAtTheTopOfTheSpaceStays() async throws {
        let source = VaultPath(rawValue: "Inbox/A.md")
        spies.files.seed(source, "x")

        let target = try await UseCases(ports: ports).move.execute(source, to: SpaceName(rawValue: "Inbox"))

        #expect(target == source)
        #expect(spies.files.calls.isEmpty)
    }

    @Test func archiveUsesTheArchiveSpaceFromTheConfig() async throws {
        let source = VaultPath(rawValue: "Inbox/A.md")
        spies.files.seed(source, NoteText.make(id: "a", title: "A", body: ""))

        let target = try await UseCases(ports: ports).archive.execute(source)

        #expect(target == VaultPath(rawValue: "Archive/A.md"))
    }

    @Test func movingIntoASubFolderFixesTheImageLinks() async throws {
        let source = VaultPath(rawValue: "Work/A.md")
        spies.files.seed(source, NoteText.make(id: "a", title: "A", body: "![](../_attachments/a.png)\n"))

        let target = try await UseCases(ports: ports).move.execute(source, toFolder: FolderPath(rawValue: "Work/Clients"))

        #expect(target == VaultPath(rawValue: "Work/Clients/A.md"))
        #expect(spies.files.text(at: target)?.contains("![](../../_attachments/a.png)") == true)
    }

    @Test func aNoteAlreadyInTheFolderStays() async throws {
        let source = VaultPath(rawValue: "Work/Clients/A.md")
        spies.files.seed(source, "x")

        let target = try await UseCases(ports: ports).move.execute(source, toFolder: FolderPath(rawValue: "Work/Clients"))

        #expect(target == source)
        #expect(spies.files.calls.isEmpty)
    }

    @Test func linksFollowTheMovedNoteInBothDirections() async throws {
        let source = VaultPath(rawValue: "Work/Plan.md")
        let reader = VaultPath(rawValue: "Home/Index.md")
        spies.files.seed(source, NoteText.make(id: "p", title: "Plan", body: "Back to [home](../Home/Index.md)."))
        spies.files.seed(reader, NoteText.make(id: "i", title: "Index", body: "See [the plan](../Work/Plan.md) and [[Work/Plan]]."))
        _ = try await UseCases(ports: ports).reindex.execute(.all)

        let outcome = try await UseCases(ports: ports).move.executeWithLinks(source, toFolder: FolderPath(rawValue: "Archive/Old"))

        let target = VaultPath(rawValue: "Archive/Old/Plan.md")
        #expect(outcome.value == target)
        #expect(Set(outcome.links.rewritten) == [target, reader])
        #expect(spies.files.text(at: reader)?.contains("See [the plan](../Archive/Old/Plan.md) and [[Archive/Plan]].") == true)
        #expect(spies.files.text(at: target)?.contains("Back to [home](../../Home/Index.md).") == true)
        #expect(spies.index.indexed[reader]?.preview.contains("Archive") == true)
        #expect(spies.history.calls.contains(.snapshot(nil)))
    }

    @Test func aMoveWithoutLinksKeepsNoVersion() async throws {
        let source = VaultPath(rawValue: "Work/Plan.md")
        spies.files.seed(source, NoteText.make(id: "p", title: "Plan", body: "No links."))

        let outcome = try await UseCases(ports: ports).move.executeWithLinks(source, toFolder: FolderPath(rawValue: "Archive"))

        #expect(outcome.links == LinkRewriteReport())
        #expect(spies.history.calls.isEmpty)
    }
}
