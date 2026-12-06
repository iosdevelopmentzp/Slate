import SwiftUI
import SlateDomain
import SlateUI

struct NoteLocationBar: View {
    @Environment(Navigator.self) private var navigator
    @Environment(EditorStore.self) private var editor
    @Environment(VaultStore.self) private var vault

    var body: some View {
        if let path = navigator.selectedFile ?? editor.document?.path {
            NoteLocationContent(path: path, spaces: vault.spaces)
        }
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
