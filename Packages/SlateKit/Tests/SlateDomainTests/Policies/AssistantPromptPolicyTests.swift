import Foundation
import Testing
@testable import SlateDomain

@Suite struct AssistantPromptPolicyTests {
    @Test func aPromptFileGivesItsNameAndText() {
        let prompt = AssistantPromptPolicy.prompt(fileName: "Release notes.md", text: "\nWrite release notes.\n")

        #expect(prompt == AssistantPrompt(id: "file:Release notes.md", title: "Release notes", instruction: "Write release notes."))
        #expect(AssistantPromptPolicy.prompt(fileName: "Empty.md", text: "  \n") == nil)
    }

    @Test func aQuestionIsItsOwnTitle() {
        #expect(AssistantPromptPolicy.question("  What is open? ")?.instruction == "What is open?")
        #expect(AssistantPromptPolicy.question(" ") == nil)
    }

    @Test func theMessageHoldsTheInstructionAndTheNote() {
        let prompt = AssistantPrompt(id: "x", title: "X", instruction: "List the steps.")

        let message = AssistantPromptPolicy.message(prompt, title: "ABC-1 Login", body: "## Plan\n\n- one")

        #expect(message.hasPrefix("List the steps.\n\n"))
        #expect(message.contains("<note title=\"ABC-1 Login\">\n## Plan\n\n- one\n</note>"))
    }

    @Test func aLongNoteIsCut() {
        let body = String(repeating: "a", count: AssistantPromptPolicy.maxNoteLength + 10)

        let message = AssistantPromptPolicy.message(AssistantPromptPolicy.builtIn[0], title: "T", body: body)

        #expect(message.contains("(The note is longer; the rest is cut.)"))
        #expect(message.count < AssistantPromptPolicy.maxNoteLength + 600)
    }
}
