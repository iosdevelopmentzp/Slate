import SwiftUI
import SlateDomain
import SlateUI

struct SettingsBackupSection: View {
    @Environment(HistoryStore.self) private var history
    @State private var remote = ""

    var body: some View {
        Section("Backup and versions") {
            VStack(alignment: .leading, spacing: TokenSpacing.xs) {
                TextField("Back up to", text: $remote, prompt: Text("git@example.com:me/notes.git"))
                    .onSubmit { history.setRemote(remote) }
                    .accessibilityLabel("Back up to")
                HStack(spacing: TokenSpacing.m) {
                    SettingsCaption("Slate keeps versions of your notes. With a git address it also sends them there.")
                    Spacer(minLength: TokenSpacing.m)
                    if history.isSnapshotting {
                        ProgressView().controlSize(.small)
                    }
                    BlockButton("Back Up Now", size: .small) {
                        history.setRemote(remote)
                        Task { await history.backUpNow() }
                    }
                    .disabled(history.isSnapshotting || remote.trimmingCharacters(in: .whitespaces).isEmpty)
                }
            }
            ClearHistoryRow()
        }
        .onAppear { remote = history.settings.remote }
        .onDisappear { history.setRemote(remote) }
    }
}

#Preview {
    Form {
        SettingsBackupSection()
    }
    .formStyle(.grouped)
    .previewEnvironment()
    .frame(width: 560, height: 240)
}
