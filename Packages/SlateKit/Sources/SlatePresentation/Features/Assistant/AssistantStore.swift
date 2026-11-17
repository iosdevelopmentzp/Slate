import Foundation
import Observation
import SlateDomain

@MainActor
@Observable
final class AssistantStore {
    private(set) var state: AssistantState = .idle
    private(set) var customPrompts: [AssistantPrompt] = []
    let prompts = AssistantPromptPolicy.builtIn

    @ObservationIgnored private let askAssistant: AskAssistantUseCase
    @ObservationIgnored private let config: any VaultConfigRepository
    @ObservationIgnored private let toaster: Toaster
    @ObservationIgnored private let activity: ActivityLog
    @ObservationIgnored private var task: Task<Void, Never>?
    @ObservationIgnored private var asked: NoteID?

    init(askAssistant: AskAssistantUseCase, config: any VaultConfigRepository, toaster: Toaster, activity: ActivityLog) {
        self.askAssistant = askAssistant
        self.config = config
        self.toaster = toaster
        self.activity = activity
    }

    func loadPrompts() async {
        do {
            customPrompts = try await config.assistantPrompts()
        } catch {
            activity.log("Cannot read the prompts", detail: error.localizedDescription, outcome: .failure)
        }
    }

    func ask(_ prompt: AssistantPrompt, note: NoteID, title: String, body: String) {
        task?.cancel()
        asked = note
        state = .asking(prompt.title)
        task = Task { [weak self] in
            guard let self else { return }
            do {
                let answer = try await askAssistant.execute(prompt, title: title, body: body)
                guard Task.isCancelled == false else { return }
                state = .answered(prompt.title, answer)
            } catch {
                guard Task.isCancelled == false else { return }
                state = .failed(prompt.title, error.localizedDescription)
                activity.log("Claude could not answer", detail: error.localizedDescription, outcome: .failure)
            }
        }
    }

    func ask(question: String, note: NoteID, title: String, body: String) {
        guard let prompt = AssistantPromptPolicy.question(question) else { return }
        ask(prompt, note: note, title: title, body: body)
    }

    func close() {
        task?.cancel()
        task = nil
        asked = nil
        state = .idle
    }

    func noteChanged(to note: NoteID?) {
        guard asked != nil, note != asked else { return }
        close()
    }

    func copyAnswer() {
        guard let answer = state.answer else { return }
        toaster.copy(answer, label: "Answer")
    }
}
