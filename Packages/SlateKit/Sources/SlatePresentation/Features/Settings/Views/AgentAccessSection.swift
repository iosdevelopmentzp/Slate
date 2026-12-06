import SwiftUI
import SlateDomain
import SlateUI

struct AgentAccessSection: View {
    @Environment(SettingsStore.self) private var settings
    @Environment(VaultStore.self) private var vault
    @Environment(\.copyToPasteboard) private var copyToPasteboard

    var body: some View {
        Section {
            ForEach(vault.spaces) { space in
                Toggle(space.folder.rawValue, isOn: Binding(
                    get: { settings.agentPermissions.canWrite(in: FolderPath(space: space.folder)) },
                    set: { allowed in Task { await settings.setAgentAccess(space.folder, allowed: allowed) } }
                ))
            }
            Toggle("Allow agents to create notes", isOn: Binding(
                get: { settings.agentPermissions.allowCreate },
                set: { allowed in Task { await settings.setAgentsMayCreate(allowed) } }
            ))
            Toggle("Allow agents to move notes to the Trash", isOn: Binding(
                get: { settings.agentPermissions.allowTrash },
                set: { allowed in Task { await settings.setAgentsMayTrash(allowed) } }
            ))
            LabeledContent {
                BlockButton("Copy", size: .small) { copyToPasteboard(AgentGuide.registration, "Command") }
            } label: {
                Text("Add to Claude Code")
                Text(AgentGuide.registration)
                    .font(TokenFont.mono)
                    .foregroundStyle(TokenColor.textSecondary)
                    .textSelection(.enabled)
            }
        } header: {
            VStack(alignment: .leading, spacing: TokenSpacing.xxs) {
                Text("AI access")
                SettingsCaption("Agents like Claude Code can read every note. Choose the folders where they may change notes. Slate keeps a version before each change.")
                    .fontWeight(.regular)
            }
        }
        .task { await settings.loadAgentPermissions() }
    }
}

#Preview {
    Form {
        AgentAccessSection()
    }
    .formStyle(.grouped)
    .previewEnvironment()
    .frame(width: 480, height: 360)
}
