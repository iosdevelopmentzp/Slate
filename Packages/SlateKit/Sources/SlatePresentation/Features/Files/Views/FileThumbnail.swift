import AppKit
import QuickLookThumbnailing
import SwiftUI
import SlateUI

struct FileThumbnail: View {
    static let side: CGFloat = 32

    let url: URL
    let isImage: Bool
    var side: CGFloat = FileThumbnail.side

    @Environment(\.displayScale) private var displayScale
    @State private var image: NSImage?

    var body: some View {
        Group {
            if let image {
                Image(nsImage: image)
                    .resizable()
                    .aspectRatio(contentMode: isImage ? .fill : .fit)
            } else {
                RoundedRectangle(cornerRadius: TokenRadius.control, style: .continuous)
                    .fill(TokenColor.cardFill)
            }
        }
        .frame(width: side, height: side)
        .clipShape(RoundedRectangle(cornerRadius: TokenRadius.control, style: .continuous))
        .accessibilityHidden(true)
        .task(id: url) {
            image = await FileThumbnailLoader.image(for: url, isImage: isImage, side: side, scale: displayScale)
        }
    }
}

#Preview("Light") {
    FileThumbnail(url: URL(fileURLWithPath: "/System/Library/CoreServices/Finder.app"), isImage: false)
        .padding()
        .preferredColorScheme(.light)
}

#Preview("Dark") {
    FileThumbnail(url: URL(fileURLWithPath: "/System/Library/CoreServices/Finder.app"), isImage: false, side: TokenLayout.controlSmall)
        .padding()
        .preferredColorScheme(.dark)
}
