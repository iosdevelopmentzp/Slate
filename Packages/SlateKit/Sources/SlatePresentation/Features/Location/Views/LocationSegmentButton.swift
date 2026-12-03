import SwiftUI
import SlateDomain
import SlateUI

struct LocationSegmentButton: View {
    let segment: LocationSegment
    let icon: String?
    let tint: Tint
    let actions: LocationActions

    @State private var isHovered = false

    var body: some View {
        Button {
            actions.reveal(segment.folder)
        } label: {
            HStack(spacing: 4) {
                if let icon {
                    Image(systemName: icon)
                        .font(.system(size: 11, weight: .medium))
                        .foregroundStyle(tint.color)
                }
                Text(segment.title)
                    .lineLimit(1)
                    .truncationMode(.middle)
            }
            .font(.callout)
            .foregroundStyle(isHovered ? Color.primary : Color.secondary)
            .padding(.horizontal, 5)
            .frame(height: IconButton.side)
            .background(Color.primary.opacity(isHovered ? 0.08 : 0), in: RoundedRectangle(cornerRadius: 6, style: .continuous))
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .onHover { isHovered = $0 }
        .hint(segment.hint)
        .contextMenu {
            Button("Show in Finder", systemImage: "folder") { actions.showInFinder(segment.folder) }
            Button("Copy Path", systemImage: "doc.on.doc") { actions.copyPath(segment.folder) }
            if let folder = segment.folder {
                Button("Copy Link", systemImage: "link") { actions.copyLink(folder) }
            }
        }
        .accessibilityLabel(segment.hint)
    }
}

#Preview("Light") {
    LocationSegmentButton(segment: NoteLocationModel.preview.segments[0], icon: "folder.fill", tint: .orange, actions: .none)
        .padding(12)
        .background(Theme.surface)
        .preferredColorScheme(.light)
}

#Preview("Dark") {
    LocationSegmentButton(segment: NoteLocationModel.preview.segments[1], icon: nil, tint: .orange, actions: .none)
        .padding(12)
        .background(Theme.surface)
        .preferredColorScheme(.dark)
}
