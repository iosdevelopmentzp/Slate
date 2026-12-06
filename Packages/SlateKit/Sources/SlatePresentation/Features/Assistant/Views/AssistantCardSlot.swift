import SwiftUI
import SlateDomain
import SlateUI

struct AssistantCardSlot: View {
    @Environment(AssistantStore.self) private var assistant
    @Environment(EditorStore.self) private var editor
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        VStack(spacing: 0) {
            if assistant.state != .idle {
                AssistantCard(
                    state: assistant.state,
                    onInsert: { answer in
                        editor.insert(answer)
                        assistant.close()
                    },
                    onCopy: { assistant.copyAnswer() },
                    onClose: { assistant.close() }
                )
                .padding(.horizontal, EditorColumnGeometry.sidePadding)
                .padding(.bottom, TokenSpacing.m)
                .transition(TokenMotion.revealTransition(edge: .top, reduceMotion: reduceMotion))
            }
        }
        .animation(TokenMotion.reveal(reduceMotion: reduceMotion), value: assistant.state)
    }
}

#Preview("Light") {
    AssistantCardSlot()
        .previewEnvironment()
        .frame(width: 640)
        .preferredColorScheme(.light)
}

#Preview("Dark") {
    AssistantCardSlot()
        .previewEnvironment()
        .frame(width: 640)
        .preferredColorScheme(.dark)
}
