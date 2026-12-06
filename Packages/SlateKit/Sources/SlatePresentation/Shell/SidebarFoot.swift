import SwiftUI
import SlateDomain
import SlateUI

struct SidebarFoot: View {
    @Environment(NoteListStore.self) private var notes
    @Environment(\.openSettings) private var openSettings

    var body: some View {
        VStack(spacing: TokenSpacing.xxs) {
            UpdateButton()
            HStack(spacing: TokenSpacing.xs) {
                SidebarSourceRow(source: .trash, title: "Trash", icon: "trash", showsCount: false, isSelected: notes.source == .trash)
                BlockIconButton(systemImage: "gearshape", hint: "Settings (⌘,)") { openSettings() }
            }
        }
        .padding(TokenSpacing.m)
    }
}

#Preview("Light") {
    SidebarFoot()
        .previewEnvironment()
        .frame(width: 220)
        .background(TokenColor.planeSidebar)
        .preferredColorScheme(.light)
}

#Preview("Dark") {
    SidebarFoot()
        .previewEnvironment()
        .frame(width: 220)
        .background(TokenColor.planeSidebar)
        .preferredColorScheme(.dark)
}
