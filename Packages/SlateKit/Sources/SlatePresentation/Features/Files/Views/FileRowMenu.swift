import SwiftUI
import SlateDomain

struct FileRowMenu: View {
    let path: VaultPath
    let onVersions: () -> Void

    @Environment(FolderFilesStore.self) private var files
    @Environment(FileViewerStore.self) private var viewer

    var body: some View {
        Button("Quick Look", systemImage: "eye") { Task { await files.quickLook(path) } }
        Button("Open", systemImage: "arrow.up.forward.app") { Task { await files.open(path) } }
        Button("Show in Finder", systemImage: "arrow.up.forward.square") { Task { await files.reveal(path) } }
        Button("Save to Downloads", systemImage: "arrow.down.to.line") { Task { await files.saveToDownloads(path) } }
        Button("Copy Path", systemImage: "doc.on.doc") { files.copyPath(path) }
        Button("Versions…", systemImage: "clock.arrow.circlepath", action: onVersions)
        Divider()
        Button("Rename", systemImage: "pencil") { files.startRename(path) }
        Button("Move to Trash", systemImage: "trash", role: .destructive) {
            Task {
                await viewer.flush()
                await files.trash(path)
            }
        }
    }
}
