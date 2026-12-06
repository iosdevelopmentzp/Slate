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
                        .font(TokenFont.meta)
                        .foregroundStyle(tint.color)
                }
                Text(segment.title)
                    .lineLimit(1)
                    .truncationMode(.middle)
            }
            .font(TokenFont.secondary)
            .foregroundStyle(isHovered ? TokenColor.textPrimary : TokenColor.textSecondary)
            .padding(.horizontal, TokenSpacing.xs)
            .frame(height: TokenLayout.controlSmall)
            .background(isHovered ? TokenColor.hoverFill : Color.clear, in: RoundedRectangle(cornerRadius: TokenRadius.control, style: .continuous))
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .onHover { isHovered = $0 }
        .animation(TokenMotion.hover(isHovered: isHovered), value: isHovered)
        .hint(segment.hint)
        .contextMenu {
            Button("Show in Finder", systemImage: "arrow.up.forward.square") { actions.showInFinder(segment.folder) }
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
        .background(TokenColor.page)
        .preferredColorScheme(.light)
}

#Preview("Dark") {
    LocationSegmentButton(segment: NoteLocationModel.preview.segments[1], icon: nil, tint: .orange, actions: .none)
        .padding(12)
        .background(TokenColor.page)
        .preferredColorScheme(.dark)
}
