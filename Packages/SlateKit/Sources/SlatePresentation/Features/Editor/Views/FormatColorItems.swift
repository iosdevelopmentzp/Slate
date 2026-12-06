import SwiftUI
import SlateEditor
import SlateUI

struct FormatColorItems: View {
    let highlights: [FormatColorModel]
    let textColors: [FormatColorModel]
    let commands: EditorCommands

    var body: some View {
        Section("Highlight") {
            ForEach(highlights) { choice in
                item(choice)
            }
        }
        Section("Text colour") {
            ForEach(textColors) { choice in
                item(choice)
            }
        }
    }

    @ViewBuilder
    private func item(_ choice: FormatColorModel) -> some View {
        if let swatch = choice.swatch {
            let toggle = Toggle(isOn: Binding(get: { choice.isCurrent }, set: { _ in commands.perform(choice.command) })) {
                Label {
                    Text(choice.title)
                } icon: {
                    Image(nsImage: ColorMenu.image(swatch))
                }
            }
            if let key = choice.key {
                toggle.keyboardShortcut(KeyEquivalent(key), modifiers: [.shift, .command])
            } else {
                toggle
            }
        } else {
            Button(choice.title) { commands.perform(choice.command) }
        }
    }
}
