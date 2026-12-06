import SwiftUI
import SlateUI

struct EditorFoldedTitle: View {
    @Environment(EditorStore.self) private var editor
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        let isFolded = editor.isHeaderFolded
        Group {
            if isFolded {
                Text(editor.title)
                    .font(TokenFont.rowTitle)
                    .foregroundStyle(TokenColor.textPrimary)
                    .lineLimit(1)
                    .truncationMode(.tail)
                    .layoutPriority(-1)
                    .transition(.opacity)
            }
        }
        .animation(TokenMotion.reveal(reduceMotion: reduceMotion), value: isFolded)
    }
}

#Preview("Light") {
    EditorFoldedTitle()
        .previewEnvironment()
        .padding()
        .preferredColorScheme(.light)
}

#Preview("Dark") {
    EditorFoldedTitle()
        .previewEnvironment()
        .padding()
        .preferredColorScheme(.dark)
}
