import Foundation
import Testing
@testable import SlateDomain

@Suite struct AgentPermissionsEditsTests {
    private let permissions = AgentPermissions(writableFolders: ["Notes", "Work"], allowCreate: true, allowTrash: false)
    private let drafts = SpaceName(rawValue: "Drafts")

    @Test func folderStepsNeedBothPlacesAllowed() throws {
        try permissions.check(.folderNew(FolderPath(rawValue: "Notes/Archive")), defaultFolder: drafts)
        try permissions.check(.folderMove(FolderPath(rawValue: "Work"), into: FolderPath(rawValue: "Notes")), defaultFolder: drafts)
        #expect(throws: AgentError.folderNotAllowed("Archive", allowed: ["Notes", "Work"])) {
            try permissions.check(.folderMove(FolderPath(rawValue: "Notes/Archive"), into: nil), defaultFolder: drafts)
        }
        #expect(throws: AgentError.folderNotAllowed("Done", allowed: ["Notes", "Work"])) {
            try permissions.check(.folderRename(FolderPath(rawValue: "Work"), name: "Done"), defaultFolder: drafts)
        }
    }

    @Test func aDeleteNeedsTheTrashAndTheFolderThatGetsTheNotes() throws {
        #expect(throws: AgentError.trashNotAllowed) {
            try permissions.check(.folderDelete(FolderPath(rawValue: "Notes/Old")), defaultFolder: drafts)
        }
        var trash = permissions
        trash.allowTrash = true
        try trash.check(.folderDelete(FolderPath(rawValue: "Notes/Old")), defaultFolder: drafts)
        #expect(throws: AgentError.folderNotAllowed("Drafts", allowed: ["Notes", "Work"])) {
            try trash.check(.folderDelete(FolderPath(rawValue: "Work")), defaultFolder: drafts)
        }
    }

    @Test func noteAndFileStepsUseTheirOwnChecks() throws {
        try permissions.check(.noteMove(VaultPath(rawValue: "Notes/A.md"), to: FolderPath(rawValue: "Work")), defaultFolder: drafts)
        try permissions.check(.folderLook(FolderPath(rawValue: "Work"), color: .red, icon: nil), defaultFolder: drafts)
        #expect(throws: AgentError.trashNotAllowed) {
            try permissions.check(.fileTrash(VaultPath(rawValue: "Notes/a.log")), defaultFolder: drafts)
        }
        #expect(throws: AgentError.folderNotAllowed("Drafts", allowed: ["Notes", "Work"])) {
            try permissions.check(.fileRename(VaultPath(rawValue: "Drafts/a.log"), name: "b"), defaultFolder: drafts)
        }
    }
}
