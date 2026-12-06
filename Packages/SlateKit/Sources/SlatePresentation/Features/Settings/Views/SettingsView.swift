import SwiftUI
import SlateUI

struct SettingsView: View {
    let page: SettingsPage

    var body: some View {
        Group {
            switch page {
            case .general: GeneralSettingsView()
            case .shortcuts: ShortcutSettingsView()
            }
        }
        .frame(minWidth: SettingsPage.minimumSize.width, minHeight: SettingsPage.minimumSize.height)
    }
}

#Preview("Light") {
    SettingsView(page: .general)
        .previewEnvironment()
        .preferredColorScheme(.light)
}

#Preview("Dark") {
    SettingsView(page: .shortcuts)
        .previewEnvironment()
        .preferredColorScheme(.dark)
}
