import SwiftUI

package struct MotionSpec: Equatable {
    package enum Curve: Equatable {
        case easeOut
        case smooth
        case fade
    }

    package let curve: Curve
    package let milliseconds: Int

    package init(curve: Curve, milliseconds: Int) {
        self.curve = curve
        self.milliseconds = milliseconds
    }

    package var animation: Animation {
        let seconds = Double(milliseconds) / 1000
        return switch curve {
        case .easeOut: .easeOut(duration: seconds)
        case .smooth: .smooth(duration: seconds)
        case .fade: .linear(duration: seconds)
        }
    }
}
