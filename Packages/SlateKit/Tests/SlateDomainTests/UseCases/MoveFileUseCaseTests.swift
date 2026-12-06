import Foundation
import SlateTestSupport
import Testing
@testable import SlateDomain

@Suite struct MoveFileUseCaseTests {
    private let ports: Ports
    private let spies: PortSpies
    private let log = VaultPath(rawValue: "Tasks/crash.log")

    init() {
        (ports, spies) = Ports.spies()
        spies.files.seed(log, "boom")
    }

    @Test func aRenameKeepsTheExtension() async throws {
        let target = try await UseCases(ports: ports).moveFile.execute(log, name: "first crash")

        #expect(target == VaultPath(rawValue: "Tasks/first crash.log"))
        #expect(spies.files.paths == [target])
    }

    @Test func aMoveKeepsTheName() async throws {
        let target = try await UseCases(ports: ports).moveFile.execute(log, toFolder: FolderPath(rawValue: "Notes/Logs"))

        #expect(target == VaultPath(rawValue: "Notes/Logs/crash.log"))
    }

    @Test func aTakenNameIsRefusedWithoutRegardToCase() async {
        spies.files.seed(VaultPath(rawValue: "Notes/Crash.LOG"), "x")

        await #expect(throws: VaultEditError.nameTaken("crash.log", in: "Notes")) {
            try await UseCases(ports: ports).moveFile.execute(log, toFolder: FolderPath(rawValue: "Notes"))
        }
    }

    @Test func aNoteNameAndAnEmptyNameAreRefused() async {
        await #expect(throws: VaultEditError.fileIsNote("plan.md")) {
            try await UseCases(ports: ports).moveFile.execute(log, name: "plan.md")
        }
        await #expect(throws: VaultEditError.badFileName(" ")) {
            try await UseCases(ports: ports).moveFile.execute(log, name: " ")
        }
        #expect(spies.files.paths == [log])
    }
}
