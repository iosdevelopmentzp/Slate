import Foundation
import SlateTestSupport
import Testing
@testable import SlateDomain

@Suite struct AskAssistantUseCaseTests {
    private let ports: Ports
    private let spies: PortSpies

    init() {
        (ports, spies) = Ports.spies()
    }

    @Test func sendsTheMessageAndTrimsTheAnswer() async throws {
        spies.assistant.answer = "\n- one\n- two\n\n"
        let prompt = AssistantPromptPolicy.builtIn[0]

        let answer = try await UseCases(ports: ports).askAssistant.execute(prompt, title: "A", body: "Body")

        #expect(answer == "- one\n- two")
        #expect(spies.assistant.messages == [AssistantPromptPolicy.message(prompt, title: "A", body: "Body")])
    }

    @Test func anEmptyAnswerIsAnError() async {
        spies.assistant.answer = "  \n"

        await #expect(throws: AssistantError.emptyAnswer) {
            try await UseCases(ports: ports).askAssistant.execute(AssistantPromptPolicy.builtIn[0], title: "A", body: "Body")
        }
    }
}
