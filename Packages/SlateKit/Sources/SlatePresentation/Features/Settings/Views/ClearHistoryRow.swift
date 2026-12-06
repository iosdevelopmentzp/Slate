import SwiftUI
import SlateUI

struct ClearHistoryRow: View {
    @Environment(VersionsStore.self) private var versions

    var body: some View {
        if versions.confirmingClear == .everything {
            BlockBanner(
                role: .danger,
                icon: "exclamationmark.triangle",
                text: "Remove every older version of every note and file? Only the notes as they are now stay. A backup remote gets the short history at the next backup."
            ) {
                BlockButton("Cancel", size: .small) { versions.cancelClear() }
                BlockButton("Clear History", role: .destructive, size: .small) {
                    Task { await versions.confirmClear() }
                }
            }
            .onDisappear { versions.cancelClear() }
        } else {
            LabeledContent {
                HStack(spacing: TokenSpacing.m) {
                    if versions.isClearing {
                        ProgressView().controlSize(.small)
                    }
                    BlockButton("Clear History…", size: .small) {
                        versions.requestClear(.everything)
                    }
                    .disabled(versions.isClearing)
                }
            } label: {
                Text("Older versions")
                SettingsCaption("They take space in the history.")
            }
        }
    }
}

#Preview("Light") {
    Form { ClearHistoryRow() }
        .formStyle(.grouped)
        .previewEnvironment()
        .frame(width: 480)
        .preferredColorScheme(.light)
}

#Preview("Dark") {
    Form { ClearHistoryRow() }
        .formStyle(.grouped)
        .previewEnvironment()
        .frame(width: 480)
        .preferredColorScheme(.dark)
}
