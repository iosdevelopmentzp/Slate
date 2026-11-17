import Foundation
import SlateTestSupport
import Testing
@testable import SlateDomain

@Suite struct ArchiveTaskLogUseCaseTests {
    private let ports: Ports
    private let spies: PortSpies
    private let path = VaultPath(rawValue: "Tasks/ABC-1 Fix login/ABC-1 Fix login.md")
    private let archivePath = VaultPath(rawValue: "Tasks/ABC-1 Fix login/ABC-1 Fix login Log archive.md")

    init() {
        (ports, spies) = Ports.spies()
    }

    private func log(_ numbers: ClosedRange<Int>) -> String {
        numbers.map { "- **2026-10-\(String(format: "%02d", $0)) 10:00** entry \($0)" }.joined(separator: "\n")
    }

    private func seedTask(entries: ClosedRange<Int>) {
        spies.files.seed(path, NoteText.make(id: "t", title: "ABC-1 Fix login", type: "task", body: "## Plan\n\n- [ ] Step\n\n## Log\n\n\(log(entries))\n"))
    }

    private func body(_ path: VaultPath) async throws -> String {
        try NoteCodec.decode(try await spies.files.read(path)).body
    }

    @Test func movesTheOldestEntriesIntoANewArchiveNote() async throws {
        seedTask(entries: 1...5)

        let archived = try #require(try await UseCases(ports: ports).logProgress.archive.execute(path, keeping: 2))

        #expect(archived.count == 3)
        #expect(archived.archive.path == archivePath)
        #expect(archived.archive.title == "ABC-1 Fix login Log archive")
        #expect(try await body(archivePath) == log(1...3) + "\n")
        #expect(try await body(path) == "## Plan\n\n- [ ] Step\n\n## Log\n\nOlder entries: [[ABC-1 Fix login Log archive]]\n\n\(log(4...5))\n")
    }

    @Test func addsToTheEndOfAnArchiveThatExistsAndSkipsWhatItHas() async throws {
        seedTask(entries: 3...6)
        spies.files.seed(archivePath, NoteText.make(id: "x", title: "ABC-1 Fix login Log archive", body: log(1...3) + "\n"))

        let archived = try #require(try await UseCases(ports: ports).logProgress.archive.execute(path, keeping: 2))

        #expect(archived.count == 2)
        #expect(try await body(archivePath) == log(1...4) + "\n")
    }

    @Test func aShortLogStays() async throws {
        seedTask(entries: 1...3)

        let archived = try await UseCases(ports: ports).logProgress.archive.execute(path)

        #expect(archived == nil)
        #expect(try await spies.files.meta(archivePath) == nil)
    }

    @Test func logProgressArchivesWhenTheLogGrowsPastTheLimit() async throws {
        seedTask(entries: 1...20)

        let logged = try await UseCases(ports: ports).logProgress.execute("New step", to: path)

        #expect(logged.archivedEntries == 1)
        #expect(logged.archive?.path == archivePath)
        #expect(logged.document.body.contains("entry 1\n") == false)
        #expect(logged.document.body.contains("New step"))
        #expect(try await body(archivePath) == log(1...1) + "\n")
    }
}
