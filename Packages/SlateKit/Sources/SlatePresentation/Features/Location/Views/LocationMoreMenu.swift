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
                .font(.callout)
                .foregroundStyle(.secondary)
                .padding(.horizontal, 4)
                .frame(height: IconButton.side)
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
        .background(Theme.surface)
        .preferredColorScheme(.light)
}

#Preview("Dark") {
    LocationMoreMenu(hidden: NoteLocationModel.preview.segments, onReveal: { _ in })
        .padding(12)
        .background(Theme.surface)
        .preferredColorScheme(.dark)
}
