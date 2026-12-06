import SwiftUI
import SlateDomain
import SlateUI

struct SettingsUpdatesSection: View {
    @Environment(UpdateStore.self) private var updates

    var body: some View {
        let model = UpdateSettingsMapper.model(state: updates.state, build: updates.build, isChecking: updates.isChecking, checkError: updates.lastError)
        Section("Updates") {
            LabeledContent {
                HStack(spacing: TokenSpacing.m) {
                    if updates.isChecking {
                        ProgressView().controlSize(.small)
                    }
                    if model.canUpdate {
                        BlockButton("Update Now", role: .primary, size: .small) { Task { await updates.update() } }
                    }
                    BlockButton("Check Now", size: .small) { Task { await updates.checkNow() } }
                        .disabled(model.canCheck == false)
                }
            } label: {
                Text(model.version)
                    .textSelection(.enabled)
                SettingsCaption(model.status)
            }
        }
    }
}

#Preview {
    Form {
        SettingsUpdatesSection()
    }
    .formStyle(.grouped)
    .previewEnvironment()
    .frame(width: 560, height: 160)
}
