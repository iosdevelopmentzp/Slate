import AppKit

nonisolated final class DiagramPicture: NSObject {
    let image: NSImage?
    let size: CGSize
    let error: String?
    let pdf: Data?

    init(image: NSImage?, size: CGSize, error: String? = nil, pdf: Data? = nil) {
        self.image = image
        self.size = size
        self.error = error
        self.pdf = pdf
    }

    func failed(_ message: String) -> DiagramPicture {
        DiagramPicture(image: image, size: size, error: message, pdf: pdf)
    }
}
