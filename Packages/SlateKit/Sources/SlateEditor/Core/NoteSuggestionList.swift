import AppKit

final class NoteSuggestionList: NSView {
    static let width: CGFloat = 300
    static let rowHeight = EditorMetrics.Control.regular
    static let inset = EditorFloatingStyle.inset
    static let textStart = EditorMetrics.Spacing.m + EditorMetrics.Control.iconColumn + EditorMetrics.Spacing.xs

    var onPick: (NoteSuggestion) -> Void = { _ in }
    private(set) var suggestions: [NoteSuggestion] = []
    private(set) var selected = 0
    private var rows: [NSView] = []

    init() {
        super.init(frame: .zero)
        isHidden = true
        setAccessibilityRole(.list)
        setAccessibilityLabel("Notes")
    }

    required init?(coder: NSCoder) {
        nil
    }

    override var isFlipped: Bool {
        true
    }

    override var wantsUpdateLayer: Bool {
        true
    }

    override func updateLayer() {
        guard let layer else { return }
        EditorFloatingStyle.apply(to: layer, bounds: bounds)
        for (index, row) in rows.enumerated() {
            row.layer?.backgroundColor = index == selected ? EditorColors.selectionColor.cgColor : NSColor.clear.cgColor
        }
    }

    override func resetCursorRects() {
        addCursorRect(bounds, cursor: .arrow)
    }

    var selectedSuggestion: NoteSuggestion? {
        suggestions.indices.contains(selected) ? suggestions[selected] : nil
    }

    func show(_ suggestions: [NoteSuggestion], below caret: CGRect, in view: NSView) {
        guard suggestions.isEmpty == false else {
            hide()
            return
        }
        if self.suggestions != suggestions {
            self.suggestions = suggestions
            selected = 0
            rebuildRows()
        }
        if superview !== view {
            view.addSubview(self)
        } else {
            view.addSubview(self, positioned: .above, relativeTo: nil)
        }
        let size = CGSize(width: Self.width, height: CGFloat(suggestions.count) * Self.rowHeight + Self.inset * 2)
        let visible = view.visibleRect
        let gap = EditorMetrics.Spacing.xs
        let x = max(min(caret.minX - Self.inset - Self.textStart, visible.maxX - size.width - gap), visible.minX + gap)
        let below = caret.maxY + gap
        let above = caret.minY - size.height - gap
        let y = below + size.height > visible.maxY && above > visible.minY ? above : below
        frame = CGRect(origin: CGPoint(x: x, y: y), size: size)
        isHidden = false
        needsDisplay = true
    }

    func hide() {
        isHidden = true
        suggestions = []
        selected = 0
    }

    func moveSelection(by offset: Int) {
        guard suggestions.isEmpty == false else { return }
        selected = (selected + offset + suggestions.count) % suggestions.count
        needsDisplay = true
    }

    private func rebuildRows() {
        rows.forEach { $0.removeFromSuperview() }
        rows = suggestions.enumerated().map { index, suggestion in
            let row = NSView(frame: CGRect(x: Self.inset, y: Self.inset + CGFloat(index) * Self.rowHeight, width: Self.width - Self.inset * 2, height: Self.rowHeight))
            row.wantsLayer = true
            row.layer?.cornerRadius = EditorFloatingStyle.innerRadius
            let icon = NSImageView(image: NSImage(systemSymbolName: suggestion.isNew ? "plus" : "doc.text", accessibilityDescription: nil) ?? NSImage())
            icon.symbolConfiguration = EditorMetrics.Font.iconColumn
            icon.contentTintColor = .secondaryLabelColor
            let side = EditorMetrics.Control.iconColumn
            icon.frame = CGRect(x: EditorMetrics.Spacing.m, y: (Self.rowHeight - side) / 2, width: side, height: side)
            let title = NSTextField(labelWithString: suggestion.isNew ? "Link to “\(suggestion.name)”" : suggestion.name)
            title.font = EditorMetrics.Font.body
            title.textColor = suggestion.isNew ? .secondaryLabelColor : .labelColor
            title.lineBreakMode = .byTruncatingTail
            let titleHeight = ceil(title.intrinsicContentSize.height)
            title.frame = CGRect(x: Self.textStart, y: (Self.rowHeight - titleHeight) / 2, width: row.frame.width - Self.textStart - EditorMetrics.Spacing.m, height: titleHeight)
            row.addSubview(icon)
            row.addSubview(title)
            row.setAccessibilityElement(true)
            row.setAccessibilityRole(.button)
            row.setAccessibilityLabel(title.stringValue)
            addSubview(row)
            return row
        }
    }

    override func mouseDown(with event: NSEvent) {
        let point = convert(event.locationInWindow, from: nil)
        guard let index = rows.firstIndex(where: { $0.frame.contains(point) }) else { return }
        selected = index
        onPick(suggestions[index])
    }
}
