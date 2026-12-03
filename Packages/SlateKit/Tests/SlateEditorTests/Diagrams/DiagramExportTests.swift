import AppKit
import Testing
@testable import SlateEditor

@MainActor
@Suite struct DiagramExportTests {
    @Test func aPictureGivesItsPDFAndAPNGTwiceAsLarge() throws {
        let picture = EditorHarness.diagramPicture(size: CGSize(width: 200, height: 100))

        let export = try #require(DiagramExport(picture))
        let bitmap = try #require(NSBitmapImageRep(data: export.png))

        #expect(export.pdf == picture.pdf)
        #expect(bitmap.pixelsWide == 400)
        #expect(bitmap.pixelsHigh == 200)
    }

    @Test func thePNGHasTheDiagramOnAWhiteBackground() throws {
        let export = try #require(DiagramExport(EditorHarness.diagramPicture(size: CGSize(width: 200, height: 100))))
        let bitmap = try #require(NSBitmapImageRep(data: export.png))

        let corner = try #require(bitmap.colorAt(x: 1, y: 1)?.usingColorSpace(.deviceRGB))
        #expect(corner.redComponent > 0.99)
        #expect(corner.greenComponent > 0.99)
        #expect(corner.blueComponent > 0.99)
        #expect(corner.alphaComponent > 0.99)
        let middle = try #require(bitmap.colorAt(x: 200, y: 100)?.usingColorSpace(.deviceRGB))
        #expect(middle.blueComponent > middle.redComponent + 0.3)
    }

    @Test func aPictureWithoutPDFGivesNothing() {
        let size = CGSize(width: 20, height: 10)

        #expect(DiagramExport(DiagramPicture(image: NSImage(size: size), size: size)) == nil)
        #expect(DiagramExport(DiagramPicture(image: nil, size: .zero, error: "Parse error")) == nil)
    }
}
