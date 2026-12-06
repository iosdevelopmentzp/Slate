import SwiftUI
import SlateUI

struct AssistantQuestionField: View {
    let onAsk: (String) -> Void

    @State private var question = ""
    @FocusState private var isFocused: Bool

    var body: some View {
        BlockPopover(title: "Ask Claude", width: .narrow) {
            TextField("Ask about this note", text: $question)
                .blockField(isFocused: isFocused)
                .focused($isFocused)
                .onSubmit(ask)
        }
        .onAppear { isFocused = true }
    }

    private func ask() {
        let text = question
        question = ""
        onAsk(text)
    }
}

#Preview("Light") {
    AssistantQuestionField { _ in }
        .preferredColorScheme(.light)
}

#Preview("Dark") {
    AssistantQuestionField { _ in }
        .preferredColorScheme(.dark)
}
