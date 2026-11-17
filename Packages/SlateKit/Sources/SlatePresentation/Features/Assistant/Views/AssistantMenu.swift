import SwiftUI
import SlateDomain
import SlateUI

struct AssistantMenu: View {
    let prompts: [AssistantPrompt]
    let customPrompts: [AssistantPrompt]
    let onPrompt: (AssistantPrompt) -> Void
    let onQuestion: (String) -> Void
    @State private var asksQuestion = false
    @State private var question = ""

    var body: some View {
        Menu {
            ForEach(prompts) { prompt in
                Button(prompt.title) { onPrompt(prompt) }
            }
            if customPrompts.isEmpty == false {
                Divider()
                ForEach(customPrompts) { prompt in
                    Button(prompt.title) { onPrompt(prompt) }
                }
            }
            Divider()
            Button("Ask a Question…") { asksQuestion = true }
        } label: {
            Image(systemName: "sparkles")
        }
        .menuStyle(.button)
        .buttonStyle(.plain)
        .menuIndicator(.hidden)
        .foregroundStyle(.secondary)
        .frame(width: IconButton.side, height: IconButton.side)
        .hint("Ask Claude about this note")
        .accessibilityLabel("Ask Claude")
        .popover(isPresented: $asksQuestion, arrowEdge: .bottom) {
            questionField
        }
    }

    private var questionField: some View {
        TextField("Ask Claude about this note", text: $question, axis: .vertical)
            .textFieldStyle(.roundedBorder)
            .lineLimit(1...4)
            .frame(width: 360)
            .padding(12)
            .onSubmit {
                let text = question
                question = ""
                asksQuestion = false
                onQuestion(text)
            }
    }
}

#Preview("Light") {
    AssistantMenu(prompts: AssistantPromptPolicy.builtIn, customPrompts: [], onPrompt: { _ in }, onQuestion: { _ in })
        .padding()
        .preferredColorScheme(.light)
}

#Preview("Dark") {
    AssistantMenu(prompts: AssistantPromptPolicy.builtIn, customPrompts: [], onPrompt: { _ in }, onQuestion: { _ in })
        .padding()
        .preferredColorScheme(.dark)
}
