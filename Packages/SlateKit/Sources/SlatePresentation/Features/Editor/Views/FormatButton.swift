import SwiftUI
import SlateEditor
import SlateUI

struct FormatButton: View {
    let model: FormatButtonModel
    let commands: EditorCommands

    var body: some View {
        BlockIconButton(systemImage: model.systemImage, hint: model.hint, size: .regular, isActive: model.isActive) {
            commands.perform(model.command)
        }
        .focusable(false)
        .disabled(model.isEnabled == false)
        .accessibilityAddTraits(model.isActive ? .isSelected : [])
    }
}

#Preview("Light") {
    FormatButton(model: .preview, commands: EditorCommands())
        .padding()
        .preferredColorScheme(.light)
}

#Preview("Dark") {
    FormatButton(model: .preview, commands: EditorCommands())
        .padding()
        .preferredColorScheme(.dark)
}
