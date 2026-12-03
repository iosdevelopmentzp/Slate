import AppKit

final class BlockIconButton: NSButton {
    static let side: CGFloat = 22

    private(set) var location: Int?
    var onPress: (Int) -> Void = { _ in }

    init(symbol: String, label: String) {
        super.init(frame: NSRect(x: 0, y: 0, width: Self.side, height: Self.side))
        image = NSImage(systemSymbolName: symbol, accessibilityDescription: label)?
            .withSymbolConfiguration(NSImage.SymbolConfiguration(pointSize: 11, weight: .medium))
        imagePosition = .imageOnly
        isBordered = false
        contentTintColor = .secondaryLabelColor
        toolTip = label
        setAccessibilityLabel(label)
        wantsLayer = true
        layer?.cornerRadius = 5
        target = self
        action = #selector(press)
        isHidden = true
    }

    required init?(coder: NSCoder) {
        nil
    }

    override func resetCursorRects() {
        addCursorRect(bounds, cursor: .arrow)
    }

    override func updateLayer() {
        layer?.backgroundColor = NSColor.controlBackgroundColor.withAlphaComponent(0.9).cgColor
    }

    func show(location: Int, at origin: CGPoint, in view: NSView) {
        self.location = location
        if superview !== view {
            view.addSubview(self)
        }
        frame = NSRect(origin: origin, size: CGSize(width: Self.side, height: Self.side))
        isHidden = false
    }

    func hide() {
        location = nil
        isHidden = true
    }

    @objc private func press() {
        guard let location else { return }
        onPress(location)
    }
}
