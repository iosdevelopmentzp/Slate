import AppKit
import QuickLookThumbnailing

enum FileThumbnailLoader {

    @concurrent
    static func image(for url: URL, isImage: Bool, side: CGFloat, scale: CGFloat) async -> NSImage? {
        let request = QLThumbnailGenerator.Request(
            fileAt: url,
            size: CGSize(width: side, height: side),
            scale: scale,
            representationTypes: isImage ? .all : .icon
        )
        return try? await QLThumbnailGenerator().generateBestRepresentation(for: request).nsImage
    }
}
