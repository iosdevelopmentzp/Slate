import AppKit

final class LinkPreviewView: NSView {
    static let tileSide = EditorMetrics.Control.regular
    static let textWidth: CGFloat = 260

    var onOpen: () -> Void = {}
    private let tile = NSView()
    private let icon = NSImageView()
    private let title = NSTextField(labelWithString: "")
    private let detail = NSTextField(labelWithString: "")
    private var isHovered = false {
        didSet { needsDisplay = true }
    }
    private var isPressed = false {
        didSet { needsDisplay = true }
    }

    init() {
        super.init(frame: .zero)
        tile.wantsLayer = true
        tile.layer?.cornerRadius = EditorMetrics.Radius.control
        icon.contentTintColor = .controlAccentColor
        icon.symbolConfiguration = EditorMetrics.Font.iconRegular
        title.font = EditorMetrics.Font.rowTitle
        detail.font = EditorMetrics.Font.meta
        detail.textColor = .secondaryLabelColor
        for label in [title, detail] {
            label.lineBreakMode = .byTruncatingMiddle
            label.setContentCompressionResistancePriority(.defaultLow, for: .horizontal)
            label.widthAnchor.constraint(lessThanOrEqualToConstant: Self.textWidth).isActive = true
        }
        let lines = NSStackView(views: [title, detail])
        lines.orientation = .vertical
        lines.alignment = .leading
        lines.spacing = 0
        icon.translatesAutoresizingMaskIntoConstraints = false
        tile.addSubview(icon)
        let row = NSStackView(views: [tile, lines])
        row.orientation = .horizontal
        row.spacing = EditorMetrics.Spacing.m
        row.edgeInsets = NSEdgeInsets(top: 0, left: EditorFloatingStyle.inset, bottom: 0, right: EditorMetrics.Spacing.m)
        row.translatesAutoresizingMaskIntoConstraints = false
        addSubview(row)
        NSLayoutConstraint.activate([
            tile.widthAnchor.constraint(equalToConstant: Self.tileSide),
            tile.heightAnchor.constraint(equalToConstant: Self.tileSide),
            icon.centerXAnchor.constraint(equalTo: tile.centerXAnchor),
            icon.centerYAnchor.constraint(equalTo: tile.centerYAnchor),
            row.leadingAnchor.constraint(equalTo: leadingAnchor),
            row.trailingAnchor.constraint(equalTo: trailingAnchor),
            row.topAnchor.constraint(equalTo: topAnchor),
            row.bottomAnchor.constraint(equalTo: bottomAnchor),
        ])
        wantsLayer = true
        setAccessibilityElement(true)
        setAccessibilityRole(.button)
    }

    required init?(coder: NSCoder) {
        nil
    }

    var titleText: String {
        title.stringValue
    }

    func show(_ preview: LinkPreview, address: String) {
        icon.image = NSImage(systemSymbolName: preview.symbol, accessibilityDescription: nil)
        title.stringValue = preview.title
        detail.stringValue = preview.detail
        toolTip = address
        setAccessibilityLabel("Open \(preview.title)")
        isHovered = false
        isPressed = false
    }

    override var wantsUpdateLayer: Bool {
        true
    }

    override func updateLayer() {
        layer?.cornerRadius = EditorFloatingStyle.innerRadius
        let fill: NSColor = isPressed ? EditorColors.pressedColor : isHovered ? EditorColors.hoverColor : .clear
        layer?.backgroundColor = fill.cgColor
        tile.layer?.backgroundColor = EditorColors.selectionColor.cgColor
    }

    override func updateTrackingAreas() {
        super.updateTrackingAreas()
        trackingAreas.forEach(removeTrackingArea)
        addTrackingArea(NSTrackingArea(rect: .zero, options: [.mouseEnteredAndExited, .activeInKeyWindow, .inVisibleRect], owner: self, userInfo: nil))
    }

    override func resetCursorRects() {
        addCursorRect(bounds, cursor: .pointingHand)
    }

    override func mouseEntered(with event: NSEvent) {
        isHovered = true
    }

    override func mouseExited(with event: NSEvent) {
        isHovered = false
    }

    override func mouseDown(with event: NSEvent) {
        isPressed = true
    }

    override func mouseUp(with event: NSEvent) {
        let inside = bounds.contains(convert(event.locationInWindow, from: nil))
        isPressed = false
        guard inside else { return }
        onOpen()
    }

    override func accessibilityPerformPress() -> Bool {
        onOpen()
        return true
    }
}
