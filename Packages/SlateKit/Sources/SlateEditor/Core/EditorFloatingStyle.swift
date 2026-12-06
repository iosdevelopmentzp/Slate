import AppKit

enum EditorFloatingStyle {
    static let radius = EditorMetrics.Radius.panel
    static let inset = EditorMetrics.Spacing.xs
    static let innerRadius = EditorMetrics.Radius.inner(outer: radius, padding: inset)

    static func apply(to layer: CALayer, bounds: CGRect) {
        layer.cornerRadius = radius
        layer.cornerCurve = .continuous
        layer.masksToBounds = false
        layer.borderWidth = EditorMetrics.Shadow.outlineWidth
        layer.borderColor = NSColor.separatorColor.cgColor
        layer.backgroundColor = EditorColors.pageColor.cgColor
        layer.shadowColor = NSColor.black.cgColor
        layer.shadowOpacity = EditorMetrics.Shadow.opacity
        layer.shadowRadius = EditorMetrics.Shadow.radius
        layer.shadowOffset = CGSize(width: 0, height: -EditorMetrics.Shadow.y)
        layer.shadowPath = CGPath(roundedRect: bounds, cornerWidth: radius, cornerHeight: radius, transform: nil)
    }
}
