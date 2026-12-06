import SwiftUI
import SlateUI

struct EditorSaveStatus: View {
    @Environment(EditorStore.self) private var editor
    @State private var isSlow = false

    var body: some View {
        let isSaving = SaveIndicatorMapper.isSaving(editor.saveState)
        Group {
            if let text = SaveIndicatorMapper.text(for: editor.saveState, isSlow: isSlow) {
                Text(text)
                    .font(TokenFont.meta)
                    .foregroundStyle(TokenColor.textSecondary)
                    .fixedSize()
                    .accessibilityLabel(text)
            }
        }
        .task(id: isSaving) {
            isSlow = false
            guard isSaving else { return }
            try? await Task.sleep(for: SaveIndicatorMapper.slowSave)
            guard Task.isCancelled == false else { return }
            isSlow = true
        }
    }
}

#Preview("Light") {
    EditorSaveStatus()
        .previewEnvironment()
        .padding()
        .preferredColorScheme(.light)
}

#Preview("Dark") {
    EditorSaveStatus()
        .previewEnvironment()
        .padding()
        .preferredColorScheme(.dark)
}
