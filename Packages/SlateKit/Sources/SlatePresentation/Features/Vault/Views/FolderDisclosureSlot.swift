import SwiftUI
import SlateUI

struct FolderDisclosureSlot: View {
    let disclosure: FolderDisclosure
    let onToggle: () -> Void

    var body: some View {
        switch disclosure {
        case .none:
            EmptyView()
        case .empty:
            Color.clear
                .frame(width: FolderRowLayout.disclosureWidth, height: FolderRowLayout.disclosureHeight)
                .accessibilityHidden(true)
        case .collapsed, .expanded:
            Button(action: onToggle) {
                Image(systemName: "chevron.right")
                    .font(TokenFont.iconSmall)
                    .foregroundStyle(TokenColor.textTertiary)
                    .rotationEffect(.degrees(disclosure == .expanded ? 90 : 0))
                    .frame(width: FolderRowLayout.disclosureWidth, height: FolderRowLayout.disclosureHeight)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel(disclosure == .expanded ? "Hide sub-folders" : "Show sub-folders")
        }
    }
}
