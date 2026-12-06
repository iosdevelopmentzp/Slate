import SwiftUI

package struct SearchField: View {
    package let prompt: String
    @Binding package var text: String
    package let keyHint: String?
    package let progress: Double?
    package let isBusy: Bool
    package let focusRequest: Int
    package let commands: SearchFieldCommands

    @State private var isFocused = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    package init(
        prompt: String,
        text: Binding<String>,
        keyHint: String? = nil,
        progress: Double? = nil,
        isBusy: Bool = false,
        focusRequest: Int = 0,
        commands: SearchFieldCommands = SearchFieldCommands()
    ) {
        self.prompt = prompt
        self._text = text
        self.keyHint = keyHint
        self.progress = progress
        self.isBusy = isBusy
        self.focusRequest = focusRequest
        self.commands = commands
    }

    package var body: some View {
        HStack(spacing: TokenSpacing.xs) {
            Image(systemName: "magnifyingglass")
                .font(TokenFont.iconSmall)
                .foregroundStyle(TokenColor.textSecondary)
                .accessibilityHidden(true)
            SearchFieldEditor(
                prompt: prompt,
                text: $text,
                accessibilityLabel: "Search",
                focusRequest: focusRequest,
                onFocusChange: { isFocused = $0 },
                commands: commands
            )
            trailing
        }
        .modifier(BlockField(isFocused: isFocused))
        .overlay(alignment: .bottomLeading) {
            line
        }
        .clipShape(RoundedRectangle(cornerRadius: TokenRadius.control, style: .continuous))
        .animation(TokenMotion.reveal(reduceMotion: reduceMotion), value: SearchFieldLine.form(progress: progress, isBusy: isBusy))
    }

    @ViewBuilder
    private var trailing: some View {
        if text.isEmpty {
            if let keyHint {
                BlockKeyHint(keyHint)
            }
        } else {
            Button {
                text = ""
            } label: {
                Image(systemName: "xmark.circle.fill")
                    .font(TokenFont.iconSmall)
                    .foregroundStyle(TokenColor.textTertiary)
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Clear search")
        }
    }

    @ViewBuilder
    private var line: some View {
        switch SearchFieldLine.form(progress: progress, isBusy: isBusy) {
        case .hidden:
            EmptyView()
        case .busy:
            Rectangle()
                .fill(TokenColor.accent.opacity(TokenColor.disabledOpacity))
                .frame(height: SearchFieldLine.height)
                .transition(.opacity)
        case .fraction(let fraction):
            GeometryReader { proxy in
                Rectangle()
                    .fill(TokenColor.accent)
                    .frame(width: proxy.size.width * fraction, height: SearchFieldLine.height)
                    .frame(maxHeight: .infinity, alignment: .bottom)
            }
            .frame(height: SearchFieldLine.height)
            .transition(.opacity)
            .accessibilityLabel("Reading notes")
        }
    }
}

#Preview("Light") {
    SearchFieldPreview()
        .preferredColorScheme(.light)
}

#Preview("Dark") {
    SearchFieldPreview()
        .preferredColorScheme(.dark)
}

private struct SearchFieldPreview: View {
    @State private var empty = ""
    @State private var query = "login"

    var body: some View {
        VStack(spacing: TokenSpacing.m) {
            SearchField(prompt: "Search in Weekly", text: $empty, keyHint: "⌘F")
            SearchField(prompt: "Search all notes", text: $query, isBusy: true)
            SearchField(prompt: "Search in Archive", text: $empty, keyHint: "⌘F", progress: 0.4)
        }
        .padding(TokenSpacing.xl)
        .frame(width: 320)
        .background(TokenColor.planeList)
    }
}
