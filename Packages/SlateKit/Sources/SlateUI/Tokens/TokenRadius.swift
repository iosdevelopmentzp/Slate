import CoreGraphics

package enum TokenRadius {
    package static let control: CGFloat = 6
    package static let row: CGFloat = 8
    package static let card: CGFloat = 10
    package static let panel: CGFloat = 12
    package static let float: CGFloat = 14
    package static let innerMinimum: CGFloat = 4

    package static let steps: [CGFloat] = [control, row, card, panel, float]

    package static func inner(outer: CGFloat, padding: CGFloat) -> CGFloat {
        max(outer - padding, innerMinimum)
    }
}
