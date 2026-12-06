import SwiftUI
import SlateUI

struct ShellHistoryButtons: View {
    @Environment(NoteListStore.self) private var noteList

    var body: some View {
        HStack(spacing: TokenSpacing.xs) {
            BlockIconButton(systemImage: "chevron.left", hint: "Back (⌃⌘←)") { noteList.goBack() }
                .disabled(noteList.canGoBack == false)
            BlockIconButton(systemImage: "chevron.right", hint: "Forward (⌃⌘→)") { noteList.goForward() }
                .disabled(noteList.canGoForward == false)
        }
    }
}

#Preview("Light") {
    ShellHistoryButtons()
        .previewEnvironment()
        .padding(TokenSpacing.l)
        .background(TokenColor.page)
        .preferredColorScheme(.light)
}

#Preview("Dark") {
    ShellHistoryButtons()
        .previewEnvironment()
        .padding(TokenSpacing.l)
        .background(TokenColor.page)
        .preferredColorScheme(.dark)
}
