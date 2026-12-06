import SwiftUI
import SlateDomain
import SlateUI

struct GeneralSettingsView: View {
    @Environment(SettingsStore.self) private var settings
    @Environment(VaultStore.self) private var vault

    var body: some View {
        @Bindable var settings = settings
        Form {
            Section("Notes folder") {
                LabeledContent {
                    BlockButton("Choose…", size: .small) { settings.changeVault() }
                } label: {
                    Text(settings.vaultPath)
                        .textSelection(.enabled)
                        .lineLimit(2)
                        .truncationMode(.middle)
                }
            }
            Section("Start") {
                Toggle(isOn: Binding(
                    get: { settings.loginStatus == .enabled || settings.loginStatus == .requiresApproval },
                    set: { enabled in Task { await settings.setLaunchAtLogin(enabled) } }
                )) {
                    Text("Open Slate at login")
                    if let hint = settings.loginHint {
                        SettingsCaption(hint)
                    }
                }
                Picker("Quick notes go to", selection: Binding(
                    get: { vault.config.captureSpace },
                    set: { space in Task { await vault.setCaptureSpace(space) } }
                )) {
                    ForEach(vault.spaces) { space in
                        Text(space.folder.rawValue).tag(space.folder)
                    }
                }
            }
            Section("Look") {
                Picker("Appearance", selection: $settings.appearance) {
                    ForEach(AppAppearance.allCases) { appearance in
                        Text(appearance.title).tag(appearance)
                    }
                }
                Picker("Text size", selection: $settings.editorFontSize) {
                    ForEach(SettingsStore.fontSizes, id: \.self) { size in
                        Text("\(size) pt").tag(size)
                    }
                }
            }
            Section("Links") {
                VStack(alignment: .leading, spacing: TokenSpacing.xs) {
                    TextField("Ticket address", text: $settings.ticketAddress, prompt: Text("https://example.atlassian.net/browse/"))
                        .accessibilityLabel("Ticket address")
                    SettingsCaption("A ticket key like ABC-123 in a note becomes a link to this address with the key at the end. In a project, file paths open in Xcode, and !123 and commit hashes open on the project's git server.")
                }
            }
            SettingsBackupSection()
            Section("Trash") {
                Picker("Keep notes in the Trash for", selection: $settings.trashRetentionDays) {
                    ForEach(SettingsStore.retentionChoices, id: \.self) { days in
                        Text("\(days) days").tag(days)
                    }
                }
            }
            AgentAccessSection()
            SettingsUpdatesSection()
            SettingsCheckUpSection()
        }
        .formStyle(.grouped)
        .task { await settings.refreshLoginStatus() }
    }
}

#Preview {
    GeneralSettingsView()
        .previewEnvironment()
        .frame(width: 560, height: 640)
}
