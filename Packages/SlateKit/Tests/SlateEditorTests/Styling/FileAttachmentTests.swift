import AppKit
import Testing
@testable import SlateEditor

@Suite struct FileAttachmentTests {
    @Test func aFileThatIsMissingIsMarked() {
        let card = FileAttachment(path: "files/report.pdf", name: "report.pdf", url: URL(fileURLWithPath: "/nonexistent-\(UUID().uuidString)/report.pdf"), colors: .system)

        #expect(card.isMissing)
    }

    @Test func aFileWithoutAnAddressIsMissing() {
        let card = FileAttachment(path: "files/report.pdf", name: "report.pdf", url: nil, colors: .system)

        #expect(card.isMissing)
    }

    @Test func aFileThatExistsIsNotMarked() throws {
        let folder = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: folder) }
        let url = folder.appendingPathComponent("notes.txt")
        try Data("text".utf8).write(to: url)

        let card = FileAttachment(path: "files/notes.txt", name: "notes.txt", url: url, colors: .system)

        #expect(card.isMissing == false)
    }
}
