import AppKit

final class TableEdgeFade: NSView {
    enum Edge {
        case leading
        case trailing
    }

    static let width = EditorMetrics.Spacing.xxl

    let edge: Edge
    private let gradient = CAGradientLayer()

    init(edge: Edge) {
        self.edge = edge
        super.init(frame: .zero)
        wantsLayer = true
        gradient.startPoint = CGPoint(x: edge == .leading ? 1 : 0, y: 0.5)
        gradient.endPoint = CGPoint(x: edge == .leading ? 0 : 1, y: 0.5)
        layer?.addSublayer(gradient)
        setAccessibilityElement(false)
    }

    required init?(coder: NSCoder) {
        nil
    }

    override var wantsUpdateLayer: Bool {
        true
    }

    override func updateLayer() {
        let page = EditorColors.pageColor
        gradient.colors = [page.withAlphaComponent(0).cgColor, page.cgColor]
    }

    override func layout() {
        super.layout()
        CATransaction.begin()
        CATransaction.setDisableActions(true)
        gradient.frame = bounds
        CATransaction.commit()
    }

    override func hitTest(_ point: NSPoint) -> NSView? {
        nil
    }

    static func frame(edge: Edge, offset: CGFloat, visibleWidth: CGFloat, height: CGFloat) -> CGRect {
        let x = edge == .leading ? offset : offset + visibleWidth - width
        return CGRect(x: x, y: 0, width: width, height: height)
    }

    static func shows(edge: Edge, offset: CGFloat, maxOffset: CGFloat) -> Bool {
        let threshold = EditorMetrics.Stroke.hairline / 2
        guard maxOffset > threshold else { return false }
        return edge == .leading ? offset > threshold : offset < maxOffset - threshold
    }
}
