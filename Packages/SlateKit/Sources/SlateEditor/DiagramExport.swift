import AppKit

package struct DiagramExport: Sendable {
    static let pixelScale: CGFloat = 2

    package let pdf: Data
    package let png: Data

    package init(pdf: Data, png: Data) {
        self.pdf = pdf
        self.png = png
    }

    init?(_ picture: DiagramPicture) {
        guard let pdf = picture.pdf, let image = picture.image,
              let png = Self.png(of: image, size: picture.size, scale: Self.pixelScale) else { return nil }
        self.init(pdf: pdf, png: png)
    }

    static func png(of image: NSImage, size: CGSize, scale: CGFloat) -> Data? {
        let width = Int((size.width * scale).rounded())
        let height = Int((size.height * scale).rounded())
        guard width > 0, height > 0,
              let bitmap = NSBitmapImageRep(bitmapDataPlanes: nil, pixelsWide: width, pixelsHigh: height, bitsPerSample: 8, samplesPerPixel: 4, hasAlpha: true, isPlanar: false, colorSpaceName: .deviceRGB, bytesPerRow: 0, bitsPerPixel: 0)
        else { return nil }
        bitmap.size = size
        guard let context = NSGraphicsContext(bitmapImageRep: bitmap) else { return nil }
        NSGraphicsContext.saveGraphicsState()
        NSGraphicsContext.current = context
        NSColor.white.setFill()
        CGRect(origin: .zero, size: size).fill()
        image.draw(in: CGRect(origin: .zero, size: size))
        NSGraphicsContext.restoreGraphicsState()
        return bitmap.representation(using: .png, properties: [:])
    }
}
