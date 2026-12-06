import SwiftUI
import SlateEditor
import SlateUI

struct FormatColorMenu: View {
    let highlights: [FormatColorModel]
    let textColors: [FormatColorModel]
    let barTint: NSColor
    let isActive: Bool
    let isEnabled: Bool
    let commands: EditorCommands

    var body: some View {
        Menu {
            FormatColorItems(highlights: highlights, textColors: textColors, commands: commands)
        } label: {
            ZStack(alignment: .bottom) {
                Image(systemName: "highlighter")
                Capsule()
                    .fill(Color(nsColor: barTint))
                    .frame(width: TokenLayout.iconColumn - TokenSpacing.xs, height: TokenSpacing.xxs)
                    .offset(y: TokenSpacing.xs)
            }
        }
        .menuStyle(.button)
        .buttonStyle(BlockIconButtonStyle(size: .regular, isActive: isActive))
        .menuIndicator(.hidden)
        .fixedSize()
        .disabled(isEnabled == false)
        .hint("Highlight and text colour (⇧⌘E for yellow)")
        .accessibilityLabel("Highlight and text colour")
    }
}

#Preview("Light") {
    FormatColorMenu(highlights: FormatBarMapper.highlightChoices(for: EditorStyleState()), textColors: FormatBarMapper.textColorChoices(for: EditorStyleState()), barTint: HighlightColor.yellow.swatch, isActive: false, isEnabled: true, commands: EditorCommands())
        .padding()
        .preferredColorScheme(.light)
}

#Preview("Dark") {
    FormatColorMenu(highlights: FormatBarMapper.highlightChoices(for: EditorStyleState()), textColors: FormatBarMapper.textColorChoices(for: EditorStyleState()), barTint: HighlightColor.green.swatch, isActive: true, isEnabled: true, commands: EditorCommands())
        .padding()
        .preferredColorScheme(.dark)
}
