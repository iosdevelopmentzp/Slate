import Foundation
import SlateTestSupport
import Testing
@testable import SlateDomain

@Suite struct RenameNoteUseCaseTests {
    private let ports: Ports
    private let spies: PortSpies
    private let path = VaultPath(rawValue: "Inbox/Old.md")

    init() {
        (ports, spies) = Ports.spies()
    }

    private func load(_ path: VaultPath) async throws -> NoteDocument {
        try NoteCodec.decode(try await spies.files.read(path))
    }

    @Test func newTitleMovesTheFileAndWritesTheTitle() async throws {
        spies.files.seed(path, NoteText.make(id: "a", title: "Old", body: "Body"))

        let result = try await UseCases(ports: ports).rename.execute(try await load(path), title: "New name", body: "Body")

        let target = VaultPath(rawValue: "Inbox/New name.md")
        #expect(result.document?.path == target)
        #expect(result.document?.title == "New name")
        #expect(spies.files.paths == [target])
        #expect(spies.index.calls == [.remove(path), .upsert(target)])
        #expect(try await load(target).header.title == "New name")
    }

    @Test func caseOnlyChangeKeepsTheFile() async throws {
        spies.files.seed(path, NoteText.make(id: "a", title: "Old", body: "Body"))

        let result = try await UseCases(ports: ports).rename.execute(try await load(path), title: "OLD", body: "Body")

        #expect(result.document?.path == path)
        #expect(result.document?.title == "OLD")
        #expect(spies.files.calls.contains { if case .move = $0 { true } else { false } } == false)
    }

    @Test func takenNameGetsANumber() async throws {
        spies.files.seed(path, NoteText.make(id: "a", title: "Old", body: "Body"))
        spies.files.seed(VaultPath(rawValue: "Inbox/New.md"), "x")

        let result = try await UseCases(ports: ports).rename.execute(try await load(path), title: "New", body: "Body")

        #expect(result.document?.path == VaultPath(rawValue: "Inbox/New 2.md"))
        #expect(result.document?.title == "New")
    }

    @Test func dailyNoteKeepsItsFileName() async throws {
        let daily = VaultPath(rawValue: "Daily/2026-10-16.md")
        spies.files.seed(daily, NoteText.make(id: "d", title: "2026-10-16", type: "daily", body: "Log"))

        let result = try await UseCases(ports: ports).rename.execute(try await load(daily), title: "Friday", body: "Log")

        #expect(result.document?.path == daily)
        #expect(result.document?.title == "Friday")
    }

    @Test func renameRewritesTheLinksInOtherNotes() async throws {
        spies.files.seed(path, NoteText.make(id: "a", title: "Old", body: "Body"))
        let linking = (1...3).map { VaultPath(rawValue: "Notes/Link \($0).md") }
        spies.files.seed(linking[0], NoteText.make(id: "l1", title: "Link 1", body: "See [[Old]]."))
        spies.files.seed(linking[1], NoteText.make(id: "l2", title: "Link 2", body: "See [[old|the old one]] and [[Old#Plan]]."))
        spies.files.seed(linking[2], NoteText.make(id: "l3", title: "Link 3", body: "See [[Inbox/Old]]."))
        let unrelated = VaultPath(rawValue: "Notes/Unrelated.md")
        spies.files.seed(unrelated, NoteText.make(id: "u", title: "Unrelated", body: "See [[Older]]."))
        _ = try await UseCases(ports: ports).reindex.execute(.all)

        let report = try await UseCases(ports: ports).rename.execute(try await load(path), title: "New", body: "Body")

        #expect(Set(report.rewritten) == Set(linking))
        #expect(report.failed.isEmpty)
        #expect(try await load(linking[0]).body == "See [[New]].")
        #expect(try await load(linking[1]).body == "See [[New|the old one]] and [[New#Plan]].")
        #expect(try await load(linking[2]).body == "See [[Inbox/New]].")
        #expect(try await load(unrelated).body == "See [[Older]].")
    }

    @Test func linksToANoteWithTheSameNameElsewhereStay() async throws {
        spies.files.seed(path, NoteText.make(id: "a", title: "Old", body: "Body"))
        let other = VaultPath(rawValue: "Notes/Old.md")
        spies.files.seed(other, NoteText.make(id: "o", title: "Old", body: "Other"))
        let neighbour = VaultPath(rawValue: "Notes/Neighbour.md")
        spies.files.seed(neighbour, NoteText.make(id: "n", title: "Neighbour", body: "See [[Old]]."))
        _ = try await UseCases(ports: ports).reindex.execute(.all)

        let report = try await UseCases(ports: ports).rename.execute(try await load(path), title: "New", body: "Body")

        #expect(report.rewritten.isEmpty)
        #expect(try await load(neighbour).body == "See [[Old]].")
    }

    @Test func markdownLinksToTheFileGetTheNewNameAfterAVersion() async throws {
        spies.files.seed(path, NoteText.make(id: "a", title: "Old", body: "Body"))
        let reader = VaultPath(rawValue: "Notes/Reader.md")
        spies.files.seed(reader, NoteText.make(id: "r", title: "Reader", body: "[old](../Inbox/Old.md#Plan) [other](../Notes/Old.md)"))
        _ = try await UseCases(ports: ports).reindex.execute(.all)

        let report = try await UseCases(ports: ports).rename.execute(try await load(path), title: "New name", body: "Body")

        #expect(report.rewritten == [reader])
        #expect(try await load(reader).body == "[old](../Inbox/New%20name.md#Plan) [other](../Notes/Old.md)")
        #expect(spies.history.calls.contains(.snapshot(nil)))
    }
}
