import AppKit

nonisolated package struct EditorColors: Equatable, Sendable {
    package var text: NSColor
    package var secondaryText: NSColor
    package var link: NSColor
    package var accent: NSColor
    package var codeBackground: NSColor
    package var rawBackground: NSColor
    package var quoteBar: NSColor
    package var checkboxBorder: NSColor
    package var divider: NSColor
    package var imageBorder: NSColor
    package var page: NSColor
    package var hoverFill: NSColor
    package var pressedFill: NSColor
    package var selectionFill: NSColor
    package var warning: NSColor
    package var overlay: NSColor
    package var handle: NSColor

    package init(
        text: NSColor,
        secondaryText: NSColor,
        link: NSColor,
        accent: NSColor,
        codeBackground: NSColor,
        rawBackground: NSColor,
        quoteBar: NSColor,
        checkboxBorder: NSColor,
        divider: NSColor,
        imageBorder: NSColor,
        page: NSColor = Self.pageColor,
        hoverFill: NSColor = Self.hoverColor,
        pressedFill: NSColor = Self.pressedColor,
        selectionFill: NSColor = Self.selectionColor,
        warning: NSColor = .systemOrange,
        overlay: NSColor = Self.overlayColor,
        handle: NSColor = Self.handleColor
    ) {
        self.text = text
        self.secondaryText = secondaryText
        self.link = link
        self.accent = accent
        self.codeBackground = codeBackground
        self.rawBackground = rawBackground
        self.quoteBar = quoteBar
        self.checkboxBorder = checkboxBorder
        self.divider = divider
        self.imageBorder = imageBorder
        self.page = page
        self.hoverFill = hoverFill
        self.pressedFill = pressedFill
        self.selectionFill = selectionFill
        self.warning = warning
        self.overlay = overlay
        self.handle = handle
    }

    package static let system = EditorColors(
        text: .labelColor,
        secondaryText: .secondaryLabelColor,
        link: .controlAccentColor,
        accent: .controlAccentColor,
        codeBackground: dynamic(light: NSColor(white: 0, alpha: 0.05), dark: NSColor(white: 1, alpha: 0.08)),
        rawBackground: dynamic(light: NSColor.systemOrange.withAlphaComponent(0.08), dark: NSColor.systemOrange.withAlphaComponent(0.12)),
        quoteBar: .controlAccentColor.withAlphaComponent(0.55),
        checkboxBorder: .tertiaryLabelColor,
        divider: .separatorColor,
        imageBorder: .separatorColor
    )

    package static let pageColor = dynamic(light: NSColor(white: 1, alpha: 1), dark: NSColor(white: 0.19, alpha: 1))
    package static let hoverColor = dynamic(light: .black.withAlphaComponent(0.06), dark: .white.withAlphaComponent(0.08))
    package static let pressedColor = dynamic(light: .black.withAlphaComponent(0.10), dark: .white.withAlphaComponent(0.12))
    package static let selectionColor = dynamicAccent(light: 0.16, dark: 0.26)
    package static let overlayColor = NSColor.black.withAlphaComponent(EditorMetrics.Opacity.overlay)
    package static let handleColor = NSColor.secondaryLabelColor.withAlphaComponent(0.45)
    package static let warningFillOpacity: CGFloat = 0.12
    package static let calloutFillOpacity: CGFloat = 0.09

    package static func dynamic(light: NSColor, dark: NSColor) -> NSColor {
        NSColor(name: nil) { appearance in
            appearance.bestMatch(from: [.aqua, .darkAqua]) == .darkAqua ? dark : light
        }
    }

    private static func dynamicAccent(light: CGFloat, dark: CGFloat) -> NSColor {
        NSColor(name: nil) { appearance in
            let alpha = appearance.bestMatch(from: [.aqua, .darkAqua]) == .darkAqua ? dark : light
            return NSColor.controlAccentColor.withAlphaComponent(alpha)
        }
    }
}
