import AppKit
import UniformTypeIdentifiers

nonisolated final class FileAttachment: NSTextAttachment {
    static let height: CGFloat = 52
    static let maxWidth: CGFloat = 360
    static let cornerRadius = EditorMetrics.Radius.card
    static let iconSize: CGFloat = 36
    static let padding = EditorMetrics.Spacing.l
    static let missingSymbol = "exclamationmark.triangle.fill"
    static let missingDetail = "File not found"

    let path: String
    let name: String
    let url: URL?
    let colors: EditorColors
    let isMissing: Bool
    private let icon: NSImage
    private let detail: String

    init(path: String, name: String, url: URL?, colors: EditorColors) {
        self.path = path
        self.name = name
        self.url = url
        self.colors = colors
        let exists = url.map { FileManager.default.fileExists(atPath: $0.path) } ?? false
        isMissing = exists == false
        icon = Self.icon(for: url, name: name, exists: exists, warning: colors.warning)
        detail = exists ? Self.detail(for: url, name: name) : Self.missingDetail
        super.init(data: nil, ofType: nil)
        allowsTextAttachmentView = false
        image = rendered(size: CGSize(width: Self.maxWidth, height: Self.height))
    }

    required init?(coder: NSCoder) {
        nil
    }

    override func attachmentBounds(for attributes: [NSAttributedString.Key: Any], location: any NSTextLocation, textContainer: NSTextContainer?, proposedLineFragment: CGRect, position: CGPoint) -> CGRect {
        let padding = textContainer?.lineFragmentPadding ?? 5
        let available = (textContainer?.size.width ?? proposedLineFragment.width) - padding * 2
        return CGRect(x: 0, y: 0, width: max(min(available, Self.maxWidth), 160).rounded(), height: Self.height)
    }

    override func image(for bounds: CGRect, attributes: [NSAttributedString.Key: Any], location: any NSTextLocation, textContainer: NSTextContainer?) -> NSImage? {
        rendered(size: bounds.size)
    }

    private static func icon(for url: URL?, name: String, exists: Bool, warning: NSColor) -> NSImage {
        if exists, let url {
            return NSWorkspace.shared.icon(forFile: url.path)
        }
        let configuration = NSImage.SymbolConfiguration(pointSize: iconSize / 2, weight: .medium).applying(.init(paletteColors: [warning]))
        return NSImage(systemSymbolName: missingSymbol, accessibilityDescription: missingDetail)?.withSymbolConfiguration(configuration) ?? NSImage()
    }

    private static func detail(for url: URL?, name: String) -> String {
        let type = UTType(filenameExtension: (name as NSString).pathExtension)
        let kind = type?.localizedDescription ?? "File"
        guard let url, let size = (try? FileManager.default.attributesOfItem(atPath: url.path))?[.size] as? Int64 else { return kind }
        return kind + " · " + ByteCountFormatter.string(fromByteCount: size, countStyle: .file)
    }

    private func rendered(size: CGSize) -> NSImage {
        let icon = icon
        let colors = colors
        let isMissing = isMissing
        let title = NSAttributedString(string: name, attributes: [
            .font: EditorMetrics.Font.rowTitle,
            .foregroundColor: colors.text,
            .paragraphStyle: Self.truncating,
        ])
        let subtitle = NSAttributedString(string: detail, attributes: [
            .font: EditorMetrics.Font.secondary,
            .foregroundColor: isMissing ? colors.warning : colors.secondaryText,
            .paragraphStyle: Self.truncating,
        ])
        let titleHeight = ceil(title.size().height)
        let subtitleHeight = ceil(subtitle.size().height)
        return NSImage(size: size, flipped: true) { rect in
            let line = EditorMetrics.Stroke.hairline
            let shape = NSBezierPath(roundedRect: rect.insetBy(dx: line / 2, dy: line / 2), xRadius: Self.cornerRadius, yRadius: Self.cornerRadius)
            (isMissing ? colors.warning.withAlphaComponent(EditorColors.warningFillOpacity) : colors.codeBackground).setFill()
            shape.fill()
            (isMissing ? colors.warning : colors.imageBorder).setStroke()
            shape.lineWidth = line
            shape.stroke()
            let iconRect = CGRect(x: rect.minX + Self.padding, y: rect.midY - Self.iconSize / 2, width: Self.iconSize, height: Self.iconSize)
            let iconSize = icon.size
            let fitted = isMissing ? CGRect(x: iconRect.midX - iconSize.width / 2, y: iconRect.midY - iconSize.height / 2, width: iconSize.width, height: iconSize.height) : iconRect
            icon.draw(in: fitted, from: .zero, operation: .sourceOver, fraction: 1, respectFlipped: true, hints: nil)
            let textX = iconRect.maxX + Self.padding
            let textWidth = max(rect.maxX - Self.padding - textX, 0)
            let top = rect.midY - (titleHeight + subtitleHeight + EditorMetrics.Spacing.xxs) / 2
            title.draw(in: CGRect(x: textX, y: top, width: textWidth, height: titleHeight))
            subtitle.draw(in: CGRect(x: textX, y: top + titleHeight + EditorMetrics.Spacing.xxs, width: textWidth, height: subtitleHeight))
            return true
        }
    }

    private static var truncating: NSParagraphStyle {
        let style = NSMutableParagraphStyle()
        style.lineBreakMode = .byTruncatingMiddle
        return style
    }
}
