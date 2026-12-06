import AppKit

final class LinkBar: NSView {
    static let height = EditorMetrics.Control.regular + EditorMetrics.Spacing.s * 2
    static let gap = EditorMetrics.Spacing.xs

    var onAction: (LinkAction, NSRange) -> Void = { _, _ in }
    private(set) var range: NSRange?
    let preview = LinkPreviewView()
    private let stack = NSStackView()
    private var buttons: [LinkAction: NSView] = [:]

    init() {
        super.init(frame: .zero)
        isHidden = true
        preview.onOpen = { [weak self] in
            guard let self, let range else { return }
            onAction(.open, range)
        }
        preview.heightAnchor.constraint(equalToConstant: Self.height - EditorFloatingStyle.inset * 2).isActive = true
        let actions = LinkAction.allCases.filter { $0 != .open }
        for action in actions { buttons[action] = button(for: action) }
        stack.setViews([preview] + actions.compactMap { buttons[$0] }, in: .leading)
        stack.orientation = .horizontal
        stack.spacing = EditorMetrics.Spacing.xxs
        stack.edgeInsets = NSEdgeInsets(top: 0, left: EditorFloatingStyle.inset, bottom: 0, right: EditorFloatingStyle.inset)
        stack.setCustomSpacing(EditorMetrics.Spacing.s, after: preview)
        stack.translatesAutoresizingMaskIntoConstraints = false
        addSubview(stack)
        NSLayoutConstraint.activate([
            stack.leadingAnchor.constraint(equalTo: leadingAnchor),
            stack.trailingAnchor.constraint(equalTo: trailingAnchor),
            stack.topAnchor.constraint(equalTo: topAnchor),
            stack.bottomAnchor.constraint(equalTo: bottomAnchor),
        ])
        setAccessibilityRole(.group)
        setAccessibilityLabel("Link")
    }

    required init?(coder: NSCoder) {
        nil
    }

    override var wantsUpdateLayer: Bool {
        true
    }

    override func updateLayer() {
        guard let layer else { return }
        EditorFloatingStyle.apply(to: layer, bounds: bounds)
    }

    override func resetCursorRects() {
        addCursorRect(bounds, cursor: .arrow)
    }

    override func mouseDown(with event: NSEvent) {}

    private func button(for action: LinkAction) -> NSView {
        let image = NSImage(systemSymbolName: action.symbol, accessibilityDescription: action.title)?
            .withSymbolConfiguration(EditorMetrics.Font.iconSmall) ?? NSImage()
        let button = NSButton(image: image, target: self, action: #selector(runAction(_:)))
        button.isBordered = false
        button.tag = action.rawValue
        button.toolTip = action.title
        button.contentTintColor = .secondaryLabelColor
        button.setAccessibilityLabel(action.title)
        button.widthAnchor.constraint(equalToConstant: EditorMetrics.Control.small).isActive = true
        button.heightAnchor.constraint(equalToConstant: EditorMetrics.Control.small).isActive = true
        return button
    }

    func show(href: String, range: NSRange, below rect: CGRect, in view: NSView) {
        show(LinkPreview(href: href), address: LinkAddress.display(href), editable: true, range: range, below: rect, in: view)
    }

    func show(reference: TextReference, text: String, range: NSRange, below rect: CGRect, in view: NSView) {
        show(LinkPreview(reference: reference), address: text, editable: false, range: range, below: rect, in: view)
    }

    private func show(_ model: LinkPreview, address: String, editable: Bool, range: NSRange, below rect: CGRect, in view: NSView) {
        self.range = range
        buttons[.edit]?.isHidden = editable == false
        buttons[.remove]?.isHidden = editable == false
        preview.show(model, address: address)
        if superview === view {
            view.addSubview(self, positioned: .above, relativeTo: nil)
        } else {
            view.addSubview(self)
        }
        let size = CGSize(width: ceil(stack.fittingSize.width), height: Self.height)
        let visible = view.visibleRect
        let margin = EditorMetrics.Spacing.xs
        let x = max(min(rect.minX, visible.maxX - size.width - margin), visible.minX + margin)
        let y = view.isFlipped ? rect.maxY + Self.gap : rect.minY - Self.gap - size.height
        frame = CGRect(origin: CGPoint(x: x, y: y), size: size)
        isHidden = false
        needsDisplay = true
    }

    func hide() {
        range = nil
        isHidden = true
    }

    @objc private func runAction(_ sender: NSButton) {
        guard let range, let action = LinkAction(rawValue: sender.tag) else { return }
        onAction(action, range)
    }
}
