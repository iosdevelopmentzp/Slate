import SwiftUI

package enum BlockRowAccess {
    package static func traits(hasAction: Bool, isSelected: Bool) -> AccessibilityTraits {
        var traits: AccessibilityTraits = []
        if hasAction {
            traits.insert(.isButton)
        }
        if isSelected {
            traits.insert(.isSelected)
        }
        return traits
    }
}
