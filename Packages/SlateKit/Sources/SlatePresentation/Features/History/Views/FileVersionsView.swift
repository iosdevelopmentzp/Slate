import SwiftUI
import SlateDomain
import SlateUI

struct FileVersionsView: View {
    @Environment(VersionsStore.self) private var versions
    let path: VaultPath

    @State private var rows: [VersionRowModel] = []

    var body: some View {
        BlockPopover(title: "Versions of \(path.fileName)") {
            if versions.isLoading, rows.isEmpty {
                ProgressView().controlSize(.small)
            } else if rows.isEmpty {
                BlockEmpty(
                    systemImage: "clock.arrow.circlepath",
                    title: "No versions yet. Files larger than 50 MB are not kept.",
                    size: .compact
                )
            } else {
                PopoverScrollList(rows, spacing: TokenSpacing.xxs) { row in
                    VersionRow(model: row, isSelected: false) {
                        HStack(spacing: TokenSpacing.xs) {
                            BlockIconButton(systemImage: "eye", hint: "Quick Look") { quickLook(row.id) }
                            BlockIconButton(systemImage: "arrow.uturn.backward", hint: "Restore this version") { restore(row.id) }
                        }
                    }
                }
            }
        }
        .onChange(of: versions.fileVersions, initial: true) { _, snapshots in
            rows = VersionRowMapper.models(for: snapshots, now: .now)
        }
        .task(id: path) {
            await versions.loadFileVersions(path)
        }
    }

    private func quickLook(_ hash: String) {
        guard let snapshot = snapshot(hash) else { return }
        Task { await versions.quickLook(snapshot, of: path) }
    }

    private func restore(_ hash: String) {
        guard let snapshot = snapshot(hash) else { return }
        Task { await versions.restoreFile(snapshot, of: path) }
    }

    private func snapshot(_ hash: String) -> Snapshot? {
        versions.fileVersions.first { $0.hash == hash }
    }
}

#Preview("Light") {
    FileVersionsView(path: VaultPath(rawValue: "Notes/screen.png"))
        .previewEnvironment()
        .preferredColorScheme(.light)
}

#Preview("Dark") {
    FileVersionsView(path: VaultPath(rawValue: "Notes/screen.png"))
        .previewEnvironment()
        .preferredColorScheme(.dark)
}
