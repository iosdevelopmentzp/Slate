import SwiftUI
import SlateUI

struct PanelToggles: View {
    @Environment(WindowLayout.self) private var layout

    static let height: CGFloat = 0

    var body: some View {
        HStack(spacing: TokenSpacing.xs) {
            BlockIconButton(systemImage: "sidebar.left", hint: sidebarHint) {
                layout.showsSidebar.toggle()
            }
            .accessibilityValue(layout.showsSidebar ? "Shown" : "Hidden")
            BlockIconButton(systemImage: "rectangle.split.3x1", hint: listHint) {
                layout.showsList.toggle()
            }
            .accessibilityValue(layout.showsList ? "Shown" : "Hidden")
        }
        .padding(.leading, TokenLayout.windowButtons)
        .frame(height: TokenLayout.toolbarHeight)
    }

    private var sidebarHint: String {
        layout.showsSidebar ? "Hide the folders (⌘0)" : "Show the folders (⌘0)"
    }

    private var listHint: String {
        layout.showsList ? "Hide the notes list (⌥⌘0)" : "Show the notes list (⌥⌘0)"
    }
}

#Preview("Light") {
    PanelToggles()
        .previewEnvironment()
        .frame(width: 200, alignment: .leading)
        .background(TokenColor.planeSidebar)
        .preferredColorScheme(.light)
}

#Preview("Dark") {
    PanelToggles()
        .previewEnvironment()
        .frame(width: 200, alignment: .leading)
        .background(TokenColor.planeSidebar)
        .preferredColorScheme(.dark)
}
