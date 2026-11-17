import Foundation
import SlateDomain
import SlateTestSupport
import Testing
@testable import SlatePresentation

@MainActor
@Suite struct AssistantStoreTests {
    private let harness = StoreHarness()
    private let note = NoteID(rawValue: "a")

    private var assistant: AssistantStore {
        harness.assistant
    }

    @Test func askShowsProgressThenTheAnswer() async throws {
        harness.spies.assistant.answer = "- one"
        harness.spies.assistant.holds = true

        assistant.ask(AssistantPromptPolicy.builtIn[0], note: note, title: "A", body: "Body")
        #expect(assistant.state == .asking("Summarize"))

        harness.spies.assistant.release()
        try await waitUntil { assistant.state == .answered("Summarize", "- one") }
    }

    @Test func aFailureShowsTheMessageAndIsLogged() async throws {
        harness.spies.assistant.error = .notInstalled

        assistant.ask(question: "What is open?", note: note, title: "A", body: "Body")

        try await waitUntil { assistant.state == .failed("What is open?", AssistantError.notInstalled.localizedDescription) }
        #expect(harness.activity.events.map(\.title) == ["Claude could not answer"])
    }

    @Test func closeDropsALateAnswer() async throws {
        harness.spies.assistant.holds = true
        assistant.ask(AssistantPromptPolicy.builtIn[0], note: note, title: "A", body: "Body")

        assistant.close()
        harness.spies.assistant.release()
        try await waitUntil { harness.spies.assistant.messages.count == 1 }

        #expect(assistant.state == .idle)
    }

    @Test func openingAnotherNoteClosesTheCard() async throws {
        assistant.ask(AssistantPromptPolicy.builtIn[0], note: note, title: "A", body: "Body")
        try await waitUntil { assistant.state.answer != nil }

        assistant.noteChanged(to: note)
        #expect(assistant.state.answer == "Answer")
        assistant.noteChanged(to: NoteID(rawValue: "b"))
        #expect(assistant.state == .idle)
    }

    @Test func copyPutsTheAnswerOnThePasteboard() async throws {
        assistant.ask(AssistantPromptPolicy.builtIn[0], note: note, title: "A", body: "Body")
        try await waitUntil { assistant.state.answer != nil }

        assistant.copyAnswer()

        #expect(harness.copied == ["Answer"])
        #expect(harness.toaster.text == "Answer copied")
    }

    @Test func loadPromptsReadsTheOwnPrompts() async {
        let own = AssistantPrompt(id: "file:R.md", title: "R", instruction: "Do R.")
        harness.spies.config.prompts = [own]

        await assistant.loadPrompts()

        #expect(assistant.customPrompts == [own])
        #expect(assistant.prompts == AssistantPromptPolicy.builtIn)
    }
}
