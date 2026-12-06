import SwiftUI
import SlateUI

struct ShellHints: View {
    @Environment(\.hintCenter) private var hintCenter

    var body: some View {
        if let hintCenter {
            HintOverlay(center: hintCenter)
        }
    }
}
