import SwiftUI

package extension View {

    func blockField(isFocused: Bool) -> some View {
        modifier(BlockField(isFocused: isFocused))
    }
}
