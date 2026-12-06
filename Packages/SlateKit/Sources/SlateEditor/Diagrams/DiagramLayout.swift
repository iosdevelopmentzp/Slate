import AppKit

nonisolated enum DiagramLayout {
    static let padding = EditorMetrics.Spacing.l
    static let topPadding: CGFloat = 28
    static let pendingHeight: CGFloat = 40
    static let errorLineHeight: CGFloat = 15
    static let errorGap = EditorMetrics.Spacing.s
    static let maxErrorLines = 4
    static let rememberedHeights = 256
    static let hiddenLineHeight: CGFloat = 0.01

    nonisolated(unsafe) static let errorFont = NSFont.monospacedSystemFont(ofSize: EditorMetrics.FontSize.meta, weight: .regular)

    static func displaySize(of size: CGSize, blockWidth: CGFloat, scale: CGFloat) -> CGSize {
        let natural = CGSize(width: size.width * scale, height: size.height * scale)
        let available = blockWidth - padding * 2
        guard available > 0, natural.width > available, natural.width > 0 else {
            return CGSize(width: natural.width.rounded(), height: natural.height.rounded())
        }
        let factor = available / natural.width
        return CGSize(width: available.rounded(), height: (natural.height * factor).rounded())
    }

    static func errorLines(_ message: String) -> [String] {
        let lines = message.components(separatedBy: .newlines).filter { $0.trimmingCharacters(in: .whitespaces).isEmpty == false }
        return Array(lines.prefix(maxErrorLines))
    }

    static func isDrawn(_ picture: DiagramPicture?) -> Bool {
        guard let picture else { return false }
        return picture.image != nil || picture.error != nil
    }

    static func areaHeight(of picture: DiagramPicture?, blockWidth: CGFloat, scale: CGFloat, lastHeight: CGFloat? = nil) -> CGFloat {
        guard let picture, isDrawn(picture) else { return lastHeight ?? pendingHeight }
        var height = topPadding + padding
        if picture.image != nil {
            height += displaySize(of: picture.size, blockWidth: blockWidth, scale: scale).height
        }
        if let error = picture.error {
            height += CGFloat(errorLines(error).count) * errorLineHeight + (picture.image == nil ? 0 : errorGap)
        }
        return height.rounded()
    }
}
