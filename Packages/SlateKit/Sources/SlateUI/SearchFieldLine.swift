import CoreGraphics

package enum SearchFieldLine: Equatable {
    case hidden
    case busy
    case fraction(Double)

    package static let height: CGFloat = TokenSpacing.xxs

    package static func form(progress: Double?, isBusy: Bool) -> SearchFieldLine {
        if let progress {
            return .fraction(min(max(progress, 0), 1))
        }
        return isBusy ? .busy : .hidden
    }
}
