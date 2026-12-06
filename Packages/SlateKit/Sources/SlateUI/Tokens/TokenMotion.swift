import SwiftUI

package enum TokenMotion {
    package static let hoverOut = MotionSpec(curve: .easeOut, milliseconds: 120)
    package static let reveal = MotionSpec(curve: .smooth, milliseconds: 180)
    package static let layout = MotionSpec(curve: .smooth, milliseconds: 260)
    package static let reducedFade = MotionSpec(curve: .fade, milliseconds: 120)

    package static func spec(_ kind: MotionKind, reduceMotion: Bool) -> MotionSpec? {
        switch kind {
        case .press:
            nil
        case .hoverIn:
            nil
        case .hoverOut:
            hoverOut
        case .reveal:
            reduceMotion ? reducedFade : reveal
        case .layout:
            reduceMotion ? reducedFade : layout
        }
    }

    package static func hover(isHovered: Bool) -> Animation? {
        spec(isHovered ? .hoverIn : .hoverOut, reduceMotion: false)?.animation
    }

    package static func reveal(reduceMotion: Bool) -> Animation? {
        spec(.reveal, reduceMotion: reduceMotion)?.animation
    }

    package static func layout(reduceMotion: Bool) -> Animation? {
        spec(.layout, reduceMotion: reduceMotion)?.animation
    }

    package static func revealTransition(edge: Edge, reduceMotion: Bool) -> AnyTransition {
        reduceMotion ? .opacity : .opacity.combined(with: .move(edge: edge))
    }
}
