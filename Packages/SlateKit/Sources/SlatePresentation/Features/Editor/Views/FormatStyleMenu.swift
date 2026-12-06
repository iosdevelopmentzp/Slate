import SwiftUI
import SlateEditor
import SlateUI

struct FormatStyleMenu: View {
    let styles: [FormatStyleModel]
    let name: String
    let isEnabled: Bool
    let commands: EditorCommands

    var body: some View {
        Menu {
            ForEach(styles) { style in
                Toggle(style.title, isOn: Binding(get: { style.isCurrent }, set: { _ in commands.perform(.style(style.id)) }))
                    .keyboardShortcut(KeyEquivalent(style.key), modifiers: [.shift, .command])
            }
        } label: {
            HStack(spacing: TokenSpacing.xs) {
                Text(name)
                    .lineLimit(1)
                Spacer(minLength: 0)
                Image(systemName: "chevron.up.chevron.down")
                    .font(TokenFont.meta)
                    .foregroundStyle(TokenColor.textSecondary)
            }
            .frame(width: FormatBarFold.styleMenuWidth - TokenSpacing.l * 2)
        }
        .menuStyle(.button)
        .buttonStyle(BlockButtonStyle(role: .plain))
        .menuIndicator(.hidden)
        .fixedSize()
        .disabled(isEnabled == false)
        .hint("Paragraph style")
        .accessibilityLabel("Paragraph style")
        .accessibilityValue(name)
    }
}

#Preview("Light") {
    FormatStyleMenu(styles: FormatBarMapper.styles(for: EditorStyleState()), name: "Body", isEnabled: true, commands: EditorCommands())
        .padding()
        .preferredColorScheme(.light)
}

#Preview("Dark") {
    FormatStyleMenu(styles: FormatBarMapper.styles(for: EditorStyleState(kind: .heading)), name: "Heading", isEnabled: true, commands: EditorCommands())
        .padding()
        .preferredColorScheme(.dark)
}
