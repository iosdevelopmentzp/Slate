import KeyboardShortcuts
import SwiftUI
import SlateUI

struct ShortcutSettingsView: View {
    var body: some View {
        Form {
            Section {
                KeyboardShortcuts.Recorder("Open Slate", name: .togglePanel)
                KeyboardShortcuts.Recorder("Quick note", name: .capture)
                KeyboardShortcuts.Recorder("New note", name: .newNote)
            } header: {
                Text("Shortcuts in every app")
            } footer: {
                SettingsCaption("These shortcuts work in every app, also when Slate is hidden.")
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
        }
        .formStyle(.grouped)
    }
}

#Preview {
    ShortcutSettingsView()
        .frame(width: 480, height: 300)
}
