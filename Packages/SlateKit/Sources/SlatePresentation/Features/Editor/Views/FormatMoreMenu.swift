import SwiftUI
import SlateEditor
import SlateUI

struct FormatMoreMenu: View {
    let groups: [[FormatButtonModel]]
    let colors: FormatColorChoices?
    let commands: EditorCommands

    var body: some View {
        BlockIconMenu(systemImage: "ellipsis", hint: "More formatting", size: .regular) {
            ForEach(Array(groups.enumerated()), id: \.offset) { index, group in
                if index > 0 {
                    Divider()
                }
                ForEach(group) { model in
                    item(model)
                }
                if index == 0, let colors {
                    Menu("Highlight and Text Colour") {
                        FormatColorItems(highlights: colors.highlights, textColors: colors.textColors, commands: commands)
                    }
                    .disabled(colors.isEnabled == false)
                }
            }
        }
    }

    private func item(_ model: FormatButtonModel) -> some View {
        Toggle(isOn: Binding(get: { model.isActive }, set: { _ in commands.perform(model.command) })) {
            Label(model.title, systemImage: model.systemImage)
        }
        .disabled(model.isEnabled == false)
    }
}

#Preview("Light") {
    FormatMoreMenu(groups: FormatBarMapper.foldedGroups(.inserts, for: EditorStyleState()), colors: nil, commands: EditorCommands())
        .padding()
        .preferredColorScheme(.light)
}

#Preview("Dark") {
    FormatMoreMenu(groups: FormatBarMapper.foldedGroups(.text, for: EditorStyleState()), colors: nil, commands: EditorCommands())
        .padding()
        .preferredColorScheme(.dark)
}
