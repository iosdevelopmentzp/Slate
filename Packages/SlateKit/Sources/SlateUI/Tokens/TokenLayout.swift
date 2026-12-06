import CoreGraphics

package enum TokenLayout {
    package static let toolbarHeight: CGFloat = 44
    package static let windowButtons: CGFloat = 80
    package static let windowControls: CGFloat = windowButtons + controlSmall * 2 + TokenSpacing.xs + TokenSpacing.l
    package static let rowHeight: CGFloat = 30
    package static let compactRowHeight: CGFloat = 36
    package static let controlSmall: CGFloat = 24
    package static let controlRegular: CGFloat = 28
    package static let fieldHeight: CGFloat = 30
    package static let barHeight: CGFloat = 36
    package static let iconColumn: CGFloat = 18
    package static let textWidth: CGFloat = 720
    package static let narrowWindow: CGFloat = 900
    package static let popoverNarrow: CGFloat = 320
    package static let popoverRegular: CGFloat = 400
    package static let popoverWide: CGFloat = 640
}
