import Foundation
import SlateDomain
import Testing
@testable import SlatePresentation

@MainActor
@Suite struct SearchFieldPromptTests {
    @Test func thePromptNamesTheScope() {
        #expect(SearchFieldPrompt.text(for: .all) == "Search all notes")
        #expect(SearchFieldPrompt.text(for: .space(SpaceName(rawValue: "Work"))) == "Search in Work")
        #expect(SearchFieldPrompt.text(for: .folder(FolderPath(rawValue: "Work/Meetings/Weekly"))) == "Search in Weekly")
        #expect(SearchFieldPrompt.text(for: .trash) == "Filter the Trash by title")
    }
}
