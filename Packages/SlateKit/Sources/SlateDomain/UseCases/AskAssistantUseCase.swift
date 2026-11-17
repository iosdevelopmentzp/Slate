import Foundation

package struct AskAssistantUseCase: Sendable {
    let assistant: any AssistantRunning

    package func execute(_ prompt: AssistantPrompt, title: String, body: String) async throws -> String {
        let answer = try await assistant.ask(AssistantPromptPolicy.message(prompt, title: title, body: body))
        let trimmed = answer.trimmingCharacters(in: .whitespacesAndNewlines)
        guard trimmed.isEmpty == false else { throw AssistantError.emptyAnswer }
        return trimmed
    }
}
