import Foundation
import Testing
@testable import SlateDomain

@Suite struct AgentPathPolicyTests {
    private let root = URL(fileURLWithPath: "/vault", isDirectory: true)

    @Test func aFilePathIsRelativeOrInsideTheNotesFolder() throws {
        #expect(try AgentPathPolicy.filePath(from: "Work/App.swift", root: root) == VaultPath(rawValue: "Work/App.swift"))
        #expect(try AgentPathPolicy.filePath(from: "/vault/Work/Logs/crash.log", root: root) == VaultPath(rawValue: "Work/Logs/crash.log"))
    }

    @Test func aFilePathOutsideTheFoldersIsRefused() {
        #expect(throws: AgentError.outsideFiles("/etc/hosts")) { try AgentPathPolicy.filePath(from: "/etc/hosts", root: root) }
        #expect(throws: AgentError.outsideFiles("Work/../x.txt")) { try AgentPathPolicy.filePath(from: "Work/../x.txt", root: root) }
        #expect(throws: AgentError.outsideFiles("root.txt")) { try AgentPathPolicy.filePath(from: "root.txt", root: root) }
        #expect(throws: AgentError.outsideFiles(".slate/spaces.json")) { try AgentPathPolicy.filePath(from: ".slate/spaces.json", root: root) }
    }

    @Test func aFolderIsANameAnAbsolutePathOrAFolderLink() throws {
        let expected = FolderPath(rawValue: "Work/ABC-123 Fix login")

        #expect(try AgentPathPolicy.folder(from: "Work/ABC-123 Fix login", root: root) == expected)
        #expect(try AgentPathPolicy.folder(from: "/vault/Work/ABC-123 Fix login/", root: root) == expected)
        #expect(try AgentPathPolicy.folder(from: "slate://folder?path=Work/ABC-123%20Fix%20login", root: root) == expected)
        #expect(try AgentPathPolicy.folder(from: "/Work/Clients/", root: root) == FolderPath(rawValue: "Work/Clients"))
    }

    @Test func aFolderLinkOrPathThatLeavesTheNotesFolderIsRefused() {
        #expect(throws: AgentError.badFolder("slate://folder?path=../etc")) { try AgentPathPolicy.folder(from: "slate://folder?path=../etc", root: root) }
        #expect(throws: AgentError.badFolder("slate://open?id=x")) { try AgentPathPolicy.folder(from: "slate://open?id=x", root: root) }
        #expect(throws: AgentError.badFolder("/vault/.slate")) { try AgentPathPolicy.folder(from: "/vault/.slate", root: root) }
        #expect(throws: AgentError.badFolder("/vault")) { try AgentPathPolicy.folder(from: "/vault", root: root) }
    }

    @Test func aFileNameWithSlashesNamesSubFolders() {
        let nested = AgentPathPolicy.fileTarget(folder: "Work/Task", name: "Resources/Runs/01 Cold/X.swift")
        let plain = AgentPathPolicy.fileTarget(folder: "Work/Task", name: "X.swift")
        let none = AgentPathPolicy.fileTarget(folder: "Work/Task", name: nil)

        #expect(nested.folder == "Work/Task/Resources/Runs/01 Cold")
        #expect(nested.name == "X.swift")
        #expect(plain.folder == "Work/Task")
        #expect(plain.name == "X.swift")
        #expect(none.name == nil)
    }

    @Test func aNoteIsNotAFile() {
        #expect(throws: AgentError.isNote("Work/Plan.md")) { try AgentPathPolicy.filePath(from: "Work/Plan.md", root: root) }
    }
}
