import SwiftUI

struct ShellDetail: View {
    @Environment(Navigator.self) private var navigator

    var body: some View {
        if navigator.selectedFile != nil {
            FileViewerView()
        } else {
            EditorView()
        }
    }
}
