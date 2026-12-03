import SwiftUI
import SlateDomain
import SlateUI

struct NoteLocationBar: View {
    @Environment(Navigator.self) private var navigator
    @Environment(EditorStore.self) private var editor
    @Environment(VaultStore.self) private var vault
    @Environment(NoteListStore.self) private var noteList
    @Environment(FolderFilesStore.self) private var files

    var body: some View {
        if let path = navigator.selectedFile ?? editor.document?.path {
            LocationPath(model: NoteLocationMapper.model(for: path, spaces: vault.spaces), actions: actions)
        }
    }

    private var actions: LocationActions {
        LocationActions(
            reveal: { vault.reveal($0) },
            showInFinder: { folder in Task { await files.reveal(folder: folder) } },
            copyPath: { noteList.copyPath(folder: $0) },
            copyLink: { noteList.copyLink(folder: $0) }
        )
    }
}

#Preview("Light") {
    NoteLocationBar()
        .previewEnvironment()
        .frame(width: 400, height: 40, alignment: .leading)
        .preferredColorScheme(.light)
}

#Preview("Dark") {
    NoteLocationBar()
        .previewEnvironment()
        .frame(width: 400, height: 40, alignment: .leading)
        .preferredColorScheme(.dark)
}
