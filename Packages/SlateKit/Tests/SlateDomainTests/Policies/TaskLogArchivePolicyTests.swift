import Foundation
import Testing
@testable import SlateDomain

@Suite struct TaskLogArchivePolicyTests {
    private let section = """
    - **2026-10-01 10:00** one
    - **2026-10-02 10:00** two
      second line of two
    - **2026-10-03 10:00** three
    - **2026-10-04 10:00** four
    """

    @Test func theTitleUsesTheTicketOrTheTaskTitle() {
        #expect(TaskLogArchivePolicy.title(forTask: "ABC-123 Fix login", ticket: "ABC-123") == "ABC-123 Log archive")
        #expect(TaskLogArchivePolicy.title(forTask: "Figma to UI", ticket: nil) == "Figma to UI Log archive")
    }

    @Test func entriesKeepTheirIndentedLines() {
        let (lead, entries) = TaskLogArchivePolicy.entries(of: "Some note\n\n" + section)

        #expect(lead == ["Some note", ""])
        #expect(entries.count == 4)
        #expect(entries[1] == "- **2026-10-02 10:00** two\n  second line of two")
    }

    @Test func splitMovesTheOldestEntriesAndLinksTheArchive() throws {
        let split = try #require(TaskLogArchivePolicy.split(section, archive: "ABC-1 Log archive", keeping: 2))

        #expect(split.archived == ["- **2026-10-01 10:00** one", "- **2026-10-02 10:00** two\n  second line of two"])
        #expect(split.section == "Older entries: [[ABC-1 Log archive]]\n\n- **2026-10-03 10:00** three\n- **2026-10-04 10:00** four")
    }

    @Test func splitKeepsOneLinkAndOtherLeadText() throws {
        let text = "Older entries: [[ABC-1 Log archive]]\nRead the plan first.\n\n" + section

        let split = try #require(TaskLogArchivePolicy.split(text, archive: "ABC-1 Log archive", keeping: 3))

        #expect(split.section.hasPrefix("Older entries: [[ABC-1 Log archive]]\nRead the plan first.\n\n- **2026-10-02 10:00** two"))
        #expect(split.archived.count == 1)
    }

    @Test func aShortLogIsNotSplit() {
        #expect(TaskLogArchivePolicy.split(section, archive: "x", keeping: 4) == nil)
        #expect(TaskLogArchivePolicy.split(section, archive: "x") == nil)
    }

    @Test func missingSkipsEntriesTheArchiveAlreadyHas() {
        let archive = "- **2026-10-01 10:00** one\n"

        #expect(TaskLogArchivePolicy.missing(["- **2026-10-01 10:00** one", "- **2026-10-02 10:00** two"], in: archive) == ["- **2026-10-02 10:00** two"])
    }
}
