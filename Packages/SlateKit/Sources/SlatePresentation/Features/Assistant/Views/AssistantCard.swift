import SwiftUI
import SlateUI

struct AssistantCard: View {
    let state: AssistantState
    let onInsert: (String) -> Void
    let onCopy: () -> Void
    let onClose: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: TokenSpacing.m) {
            HStack(spacing: TokenSpacing.m) {
                Image(systemName: "sparkles")
                    .font(TokenFont.iconRegular)
                    .foregroundStyle(TokenColor.agent)
                    .frame(width: TokenLayout.iconColumn)
                    .accessibilityHidden(true)
                Text(state.title ?? "")
                    .font(TokenFont.rowTitle)
                    .foregroundStyle(TokenColor.textPrimary)
                    .lineLimit(1)
                Spacer(minLength: TokenSpacing.m)
                actions
            }
            content
        }
        .padding(.horizontal, TokenSpacing.xl)
        .padding(.vertical, TokenSpacing.l)
        .background(TokenColor.agent.opacity(TokenColor.tintFillOpacity), in: RoundedRectangle(cornerRadius: TokenRadius.panel, style: .continuous))
        .accessibilityElement(children: .contain)
    }

    @ViewBuilder
    private var actions: some View {
        HStack(spacing: TokenSpacing.xs) {
            if let answer = state.answer {
                BlockButton("Insert", role: .primary, size: .small) { onInsert(answer) }
                    .hint("Put the answer into the note at the caret")
                BlockButton("Copy", size: .small, action: onCopy)
            }
            if case .asking = state {
                BlockButton("Stop", size: .small, action: onClose)
            } else {
                BlockButton("Close", size: .small, action: onClose)
            }
        }
    }

    @ViewBuilder
    private var content: some View {
        switch state {
        case .idle:
            EmptyView()
        case .asking:
            HStack(spacing: TokenSpacing.m) {
                ProgressView()
                    .controlSize(.small)
                Text("Claude is reading the note…")
                    .font(TokenFont.body)
                    .foregroundStyle(TokenColor.textSecondary)
            }
        case .answered(_, let answer):
            ScrollView {
                Text(answer)
                    .font(TokenFont.body)
                    .foregroundStyle(TokenColor.textPrimary)
                    .textSelection(.enabled)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
            .frame(maxHeight: TokenLayout.popoverRegular / 2)
            .fixedSize(horizontal: false, vertical: true)
        case .failed(_, let message):
            Label(message, systemImage: "exclamationmark.triangle")
                .font(TokenFont.body)
                .foregroundStyle(TokenColor.warning)
        }
    }
}

#Preview("Light") {
    VStack {
        AssistantCard(state: .asking("Summarise"), onInsert: { _ in }, onCopy: {}, onClose: {})
        AssistantCard(state: .answered("Summarise", "- The login keeps the email.\n- Two questions are open."), onInsert: { _ in }, onCopy: {}, onClose: {})
        AssistantCard(state: .failed("Summarise", "Slate cannot find the claude command."), onInsert: { _ in }, onCopy: {}, onClose: {})
    }
    .padding()
    .frame(width: 640)
    .background(TokenColor.page)
    .preferredColorScheme(.light)
}

#Preview("Dark") {
    AssistantCard(state: .answered("Summarise", "- The login keeps the email."), onInsert: { _ in }, onCopy: {}, onClose: {})
        .padding()
        .frame(width: 640)
        .background(TokenColor.page)
        .preferredColorScheme(.dark)
}
