import SwiftUI
import SlateDomain
import SlateUI

struct SidebarSourceRow: View {
    let source: ListSource
    let title: String
    let icon: String
    let showsCount: Bool
    let isSelected: Bool

    @Environment(NoteListStore.self) private var notes
    @Environment(SearchStore.self) private var search
    @Environment(WindowLayout.self) private var layout
    @Environment(ShellFocus.self) private var focus

    var body: some View {
        BlockRow(
            isSelected: isSelected,
            isActiveColumn: isSelected && focus.isActive(.sidebar),
            isFocused: isSelected && focus.ringsRows(in: .sidebar),
            action: show
        ) {
            FolderRow(
                title: title,
                icon: icon,
                tint: TokenColor.textSecondary,
                count: showsCount ? notes.count(in: nil) : nil
            )
        }
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(isSelected ? [.isButton, .isSelected] : .isButton)
    }

    private func show() {
        focus.focusByPointer(.sidebar)
        search.clear()
        notes.show(source)
        layout.showsList = true
    }
}

#Preview("Light") {
    SidebarSourceRow(source: .all, title: "All notes", icon: "tray.full", showsCount: true, isSelected: true)
        .previewEnvironment()
        .padding(TokenSpacing.m)
        .frame(width: 220)
        .background(TokenColor.planeSidebar)
        .preferredColorScheme(.light)
}

#Preview("Dark") {
    SidebarSourceRow(source: .trash, title: "Trash", icon: "trash", showsCount: false, isSelected: false)
        .previewEnvironment()
        .padding(TokenSpacing.m)
        .frame(width: 220)
        .background(TokenColor.planeSidebar)
        .preferredColorScheme(.dark)
}
