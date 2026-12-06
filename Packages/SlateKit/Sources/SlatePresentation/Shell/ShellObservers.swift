import SwiftUI

struct ShellObservers: ViewModifier {
    @Environment(NoteListStore.self) private var noteList
    @Environment(EditorStore.self) private var editor
    @Environment(FileViewerStore.self) private var fileViewer
    @Environment(Navigator.self) private var navigator
    @Environment(WindowLayout.self) private var layout
    @Environment(SearchStore.self) private var search

    func body(content: Content) -> some View {
        content
            .task(id: layout.openCount) {
                await noteList.refresh()
            }
            .onChange(of: noteList.source) {
                layout.showsList = true
            }
            .onChange(of: navigator.revealCount) {
                search.clear()
                layout.showsList = true
            }
            .onChange(of: navigator.selectedNote, initial: true) { _, id in
                Task { await editor.open(id) }
            }
            .onChange(of: navigator.selectedFile, initial: true) { _, path in
                Task { await fileViewer.open(path) }
            }
    }
}
