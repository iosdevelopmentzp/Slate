import SwiftUI
import SlateDomain
import SlateUI

struct LocationMoreMenu: View {
    let hidden: [LocationSegment]
    let onReveal: (FolderPath?) -> Void

    var body: some View {
        Menu {
            ForEach(hidden) { segment in
                Button(segment.title, systemImage: "folder") { onReveal(segment.folder) }
            }
        } label: {
            Text("…")
                .font(TokenFont.secondary)
                .foregroundStyle(TokenColor.textSecondary)
                .padding(.horizontal, TokenSpacing.xs)
                .frame(height: TokenLayout.controlSmall)
                .contentShape(Rectangle())
        }
        .menuStyle(.button)
        .buttonStyle(.plain)
        .menuIndicator(.hidden)
        .fixedSize()
        .hint(hidden.map(\.title).joined(separator: " › "))
        .accessibilityLabel("More folders")
    }
}

#Preview("Light") {
    LocationMoreMenu(hidden: NoteLocationModel.preview.segments, onReveal: { _ in })
        .padding(12)
        .background(TokenColor.page)
        .preferredColorScheme(.light)
}

#Preview("Dark") {
    LocationMoreMenu(hidden: NoteLocationModel.preview.segments, onReveal: { _ in })
        .padding(12)
        .background(TokenColor.page)
        .preferredColorScheme(.dark)
}
