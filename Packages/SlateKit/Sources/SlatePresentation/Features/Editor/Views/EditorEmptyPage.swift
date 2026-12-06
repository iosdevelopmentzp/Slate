import SwiftUI
import SlateUI

struct EditorEmptyPage: View {
    @Environment(NoteListStore.self) private var noteList

    var body: some View {
        BlockEmpty(systemImage: "note.text", title: "Pick a note or press ⌘N.", actionTitle: "New Note") {
            Task { await noteList.createNote() }
        }
        .background(TokenColor.page)
    }
}

#Preview("Light") {
    EditorEmptyPage()
        .previewEnvironment()
        .frame(width: 480, height: 360)
        .preferredColorScheme(.light)
}

#Preview("Dark") {
    EditorEmptyPage()
        .previewEnvironment()
        .frame(width: 480, height: 360)
        .preferredColorScheme(.dark)
}
