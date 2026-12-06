import AppKit

nonisolated package enum EditorMetrics {
    package enum Spacing {
        package static let xxs: CGFloat = 2
        package static let xs: CGFloat = 4
        package static let s: CGFloat = 6
        package static let m: CGFloat = 8
        package static let l: CGFloat = 12
        package static let xl: CGFloat = 16
        package static let xxl: CGFloat = 24
    }

    package enum Radius {
        package static let control: CGFloat = 6
        package static let row: CGFloat = 8
        package static let card: CGFloat = 10
        package static let panel: CGFloat = 12
        package static let float: CGFloat = 14
        package static let innerMinimum: CGFloat = 4

        package static func inner(outer: CGFloat, padding: CGFloat) -> CGFloat {
            max(outer - padding, innerMinimum)
        }
    }

    package enum Control {
        package static let small: CGFloat = 24
        package static let regular: CGFloat = 28
        package static let iconColumn: CGFloat = 18
        package static let rowHeight: CGFloat = 30
        package static let handle: CGFloat = 16
    }

    package enum FontSize {
        package static let body: CGFloat = 13
        package static let secondary: CGFloat = 12
        package static let meta: CGFloat = 11
        package static let iconSmall: CGFloat = 12
        package static let iconRegular: CGFloat = 13
        package static let iconColumn: CGFloat = 14
    }

    package enum Font {
        nonisolated(unsafe) package static let body = NSFont.systemFont(ofSize: FontSize.body)
        nonisolated(unsafe) package static let rowTitle = NSFont.systemFont(ofSize: FontSize.body, weight: .semibold)
        nonisolated(unsafe) package static let secondary = NSFont.systemFont(ofSize: FontSize.secondary)
        nonisolated(unsafe) package static let meta = NSFont.systemFont(ofSize: FontSize.meta)
        nonisolated(unsafe) package static let metaMedium = NSFont.systemFont(ofSize: FontSize.meta, weight: .medium)
        nonisolated(unsafe) package static let mono = NSFont.monospacedSystemFont(ofSize: FontSize.secondary, weight: .regular)
        nonisolated(unsafe) package static let iconSmall = NSImage.SymbolConfiguration(pointSize: FontSize.iconSmall, weight: .medium)
        nonisolated(unsafe) package static let iconRegular = NSImage.SymbolConfiguration(pointSize: FontSize.iconRegular, weight: .medium)
        nonisolated(unsafe) package static let iconColumn = NSImage.SymbolConfiguration(pointSize: FontSize.iconColumn, weight: .regular)
    }

    package enum Shadow {
        package static let opacity: Float = 0.16
        package static let radius: CGFloat = 16
        package static let y: CGFloat = 6
        package static let outlineWidth: CGFloat = 0.5
    }

    package enum Motion {
        package static let hoverOutMilliseconds = 120
        package static let restMilliseconds = 120
        package static var rest: Duration { .milliseconds(restMilliseconds) }
    }

    package enum Opacity {
        package static let disabled: CGFloat = 0.4
        package static let overlay: CGFloat = 0.55
    }

    package enum Callout {
        package static let gap = Spacing.s
        package static let radius = Radius.row
        package static let bar: CGFloat = 3
    }

    package enum Stroke {
        package static let hairline: CGFloat = 1
        package static let accent: CGFloat = 2
        package static let drop: CGFloat = 3
    }
}
