import SwiftUI
import SlateDomain
import SlateUI

struct SettingsCheckUpSection: View {
    @Environment(SettingsStore.self) private var settings
    @State private var showsActivity = false

    var body: some View {
        Section("Check-up") {
            ForEach(settings.checks) { check in
                LabeledContent {
                    Text(check.detail)
                        .font(TokenFont.secondary)
                        .foregroundStyle(TokenColor.textSecondary)
                        .lineLimit(2)
                        .multilineTextAlignment(.trailing)
                        .textSelection(.enabled)
                } label: {
                    Label {
                        Text(check.title)
                    } icon: {
                        Image(systemName: check.isOK ? "checkmark.circle.fill" : "exclamationmark.triangle.fill")
                            .foregroundStyle(check.isOK ? TokenColor.success : TokenColor.warning)
                            .accessibilityLabel(check.isOK ? "OK" : "Problem")
                    }
                }
            }
            LabeledContent {
                HStack(spacing: TokenSpacing.m) {
                    if settings.isRebuilding {
                        ProgressView().controlSize(.small)
                    }
                    BlockButton("Rebuild", size: .small) { Task { await settings.rebuildIndex() } }
                        .disabled(settings.isRebuilding)
                }
            } label: {
                Text("Rebuild search")
                SettingsCaption("Reads every note again. Your notes do not change.")
            }
            HStack(spacing: TokenSpacing.xs) {
                BlockButton("Check Again", size: .small) { Task { await settings.runDoctor() } }
                    .disabled(settings.isChecking)
                BlockButton("Activity", size: .small) { showsActivity.toggle() }
                    .popover(isPresented: $showsActivity, arrowEdge: .bottom) {
                        ActivityView()
                    }
                Spacer()
            }
        }
        .task { await settings.runDoctor() }
    }
}

#Preview {
    Form {
        SettingsCheckUpSection()
    }
    .formStyle(.grouped)
    .previewEnvironment()
    .frame(width: 560, height: 300)
}
