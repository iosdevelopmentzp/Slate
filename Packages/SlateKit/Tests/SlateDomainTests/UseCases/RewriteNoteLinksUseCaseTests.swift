import Foundation
import SlateTestSupport
import Testing
@testable import SlateDomain

@Suite struct RewriteNoteLinksUseCaseTests {
    private let ports: Ports
    private let spies: PortSpies
    private let links: RewriteNoteLinksUseCase
    private let plan = VaultPath(rawValue: "Work/Plan.md")
    private let index = VaultPath(rawValue: "Home/Index.md")

    init() {
        (ports, spies) = Ports.spies()
        links = RewriteNoteLinksUseCase(files: ports.files, index: ports.index, snapshot: UseCases(ports: ports).snapshot)
    }

    private func seed() async throws {
        spies.files.seed(plan, NoteText.make(id: "p", title: "Plan", body: "Back to [home](../Home/Index.md)."))
        spies.files.seed(index, NoteText.make(id: "i", title: "Index", body: "See [the plan](../Work/Plan.md)."))
        spies.files.seed(VaultPath(rawValue: "Home/Other.md"), NoteText.make(id: "o", title: "Other", body: "Nothing here."))
        _ = try await UseCases(ports: ports).reindex.execute(.all)
    }

    @Test func findsTheNotesThatLinkToAMovedNoteFromTheIndex() async throws {
        try await seed()

        #expect(try await links.linkingNotes(to: [plan]) == [index])
    }

    @Test func listsTheNotesOfAFolder() async throws {
        try await seed()

        #expect(try await links.notes(in: FolderPath(rawValue: "Home")).sorted { $0.rawValue < $1.rawValue } == [index, VaultPath(rawValue: "Home/Other.md")])
    }

    @Test func rewritesBothDirectionsAndKeepsAVersionFirst() async throws {
        try await seed()
        let linking = try await links.linkingNotes(to: [plan])
        let target = VaultPath(rawValue: "Archive/2026/Plan.md")
        try await spies.files.move(from: plan, to: target)

        let report = await links.execute(NoteMoveMap(from: plan, to: target), linking: linking)

        #expect(Set(report.rewritten) == [target, index])
        #expect(report.failed.isEmpty)
        #expect(spies.files.text(at: index)?.contains("[the plan](../Archive/2026/Plan.md)") == true)
        #expect(spies.files.text(at: target)?.contains("[home](../../Home/Index.md)") == true)
        #expect(spies.history.calls.contains(.snapshot(nil)))
    }

    @Test func nothingToChangeKeepsNoVersion() async throws {
        try await seed()
        let target = VaultPath(rawValue: "Archive/Plan.md")
        spies.files.seed(VaultPath(rawValue: "Archive/Plan.md"), "plain")

        let report = await links.execute(NoteMoveMap(from: VaultPath(rawValue: "Archive/Old.md"), to: target), linking: [])

        #expect(report == LinkRewriteReport())
        #expect(spies.history.calls.isEmpty)
    }

    @Test func aNoteThatCannotBeReadIsReported() async throws {
        let report = await links.execute(NoteMoveMap(from: plan, to: VaultPath(rawValue: "Archive/Plan.md")), linking: [index])

        #expect(report.rewritten.isEmpty)
        #expect(report.failed == [VaultPath(rawValue: "Archive/Plan.md"), index])
    }
}
