import CoreGraphics

package struct ScrollEdge: Equatable {
    package static let band: CGFloat = 12

    package let threshold: CGFloat

    package init(threshold: CGFloat) {
        self.threshold = threshold
    }

    package func isPast(offset: CGFloat, wasPast: Bool) -> Bool {
        guard threshold > 0 else { return false }
        return wasPast ? offset > threshold - Self.band : offset >= threshold
    }
}
