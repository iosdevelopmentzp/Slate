import SwiftUI
import SlateDomain
import SlateUI

struct NoteLocationContent: View, Equatable {
    let path: VaultPath
    let spaces: [Space]

    @Environment(VaultStore.self) private var vault
    @Environment(NoteListStore.self) private var noteList
    @Environment(FolderFilesStore.self) private var files

    var body: some View {
        LocationPath(model: NoteLocationMapper.model(for: path, spaces: spaces), actions: actions)
    }

    private var actions: LocationActions {
        LocationActions(
            reveal: { vault.reveal($0) },
            showInFinder: { folder in Task { await files.reveal(folder: folder) } },
            copyPath: { noteList.copyPath(folder: $0) },
            copyLink: { noteList.copyLink(folder: $0) }
        )
    }

    nonisolated static func == (lhs: NoteLocationContent, rhs: NoteLocationContent) -> Bool {
        lhs.path == rhs.path && lhs.spaces == rhs.spaces
    }
}

#Preview("Light") {
    NoteLocationContent(path: VaultPath(rawValue: "Work/iOS/ABC-123 Login/ABC-123 Login.md"), spaces: [])
        .previewEnvironment()
        .frame(width: 400, height: 40, alignment: .leading)
        .preferredColorScheme(.light)
}

#Preview("Dark") {
    NoteLocationContent(path: VaultPath(rawValue: "Work/iOS/ABC-123 Login/ABC-123 Login.md"), spaces: [])
        .previewEnvironment()
        .frame(width: 400, height: 40, alignment: .leading)
        .preferredColorScheme(.dark)
}
