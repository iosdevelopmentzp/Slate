import SwiftUI
import SlateDomain

struct AssistantMenuItems: View {
    let prompts: [AssistantPrompt]
    let customPrompts: [AssistantPrompt]
    let onPrompt: (AssistantPrompt) -> Void
    let onQuestion: () -> Void

    var body: some View {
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
        Button("Ask a Question…", action: onQuestion)
    }
}

#Preview("Light") {
    Menu("Ask Claude") {
        AssistantMenuItems(prompts: AssistantPromptPolicy.builtIn, customPrompts: [], onPrompt: { _ in }, onQuestion: {})
    }
    .padding()
    .preferredColorScheme(.light)
}

#Preview("Dark") {
    Menu("Ask Claude") {
        AssistantMenuItems(prompts: AssistantPromptPolicy.builtIn, customPrompts: [], onPrompt: { _ in }, onQuestion: {})
    }
    .padding()
    .preferredColorScheme(.dark)
}
