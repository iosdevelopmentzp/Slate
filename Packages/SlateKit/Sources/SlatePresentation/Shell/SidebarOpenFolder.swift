import SwiftUI
import SlateDomain

struct SidebarOpenFolder: View {
    @Binding var folder: FolderPath?

    @Environment(Navigator.self) private var navigator
    @Environment(EditorStore.self) private var editor

    var body: some View {
        Color.clear
            .accessibilityHidden(true)
            .onChange(of: openFolder, initial: true) { _, found in
                folder = found
            }
    }

    private var openFolder: FolderPath? {
        if let file = navigator.selectedFile {
            return file.folderPath
        }
        guard navigator.selectedNote != nil else { return nil }
        return editor.document?.path.folderPath
    }
}
