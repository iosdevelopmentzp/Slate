import SwiftUI
import SlateUI

struct AssistantCard: View {
    let state: AssistantState
    let onInsert: (String) -> Void
    let onCopy: () -> Void
    let onClose: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 8) {
                Label(state.title ?? "", systemImage: "sparkles")
                    .font(.callout.weight(.semibold))
                    .lineLimit(1)
                Spacer(minLength: 8)
                actions
            }
            content
        }
        .controlSize(.small)
        .padding(Theme.cardPadding)
        .background(Tint.purple.color.opacity(0.08), in: RoundedRectangle(cornerRadius: Theme.cardRadius, style: .continuous))
    }

    @ViewBuilder
    private var actions: some View {
        if let answer = state.answer {
            Button("Insert") { onInsert(answer) }
                .hint("Put the answer into the note at the caret")
            Button("Copy", action: onCopy)
        }
        if case .asking = state {
            Button("Stop", action: onClose)
        } else {
            Button("Close", action: onClose)
        }
    }

    @ViewBuilder
    private var content: some View {
        switch state {
        case .idle:
            EmptyView()
        case .asking:
            HStack(spacing: 8) {
                ProgressView()
                    .controlSize(.small)
                Text("Claude is reading the note…")
                    .foregroundStyle(.secondary)
            }
        case .answered(_, let answer):
            ScrollView {
                Text(answer)
                    .textSelection(.enabled)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
            .frame(maxHeight: 220)
            .fixedSize(horizontal: false, vertical: true)
        case .failed(_, let message):
            Label(message, systemImage: "exclamationmark.triangle.fill")
                .foregroundStyle(Tint.orange.color)
        }
    }
}

#Preview("Light") {
    VStack {
        AssistantCard(state: .asking("Summarize"), onInsert: { _ in }, onCopy: {}, onClose: {})
        AssistantCard(state: .answered("Summarize", "- The login keeps the email.\n- Two questions are open."), onInsert: { _ in }, onCopy: {}, onClose: {})
        AssistantCard(state: .failed("Summarize", "Slate cannot find the claude command."), onInsert: { _ in }, onCopy: {}, onClose: {})
    }
    .padding()
    .frame(width: 640)
    .preferredColorScheme(.light)
}

#Preview("Dark") {
    AssistantCard(state: .answered("Summarize", "- The login keeps the email."), onInsert: { _ in }, onCopy: {}, onClose: {})
        .padding()
        .frame(width: 640)
        .preferredColorScheme(.dark)
}
