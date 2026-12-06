import SwiftUI
import SlateUI

struct EditorQuietFade: ViewModifier {
    @Environment(EditorStore.self) private var editor
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    func body(content: Content) -> some View {
        let isQuiet = editor.isPageQuiet
        content
            .opacity(isQuiet ? TokenColor.disabledOpacity : 1)
            .animation(isQuiet ? TokenMotion.reveal(reduceMotion: reduceMotion) : nil, value: isQuiet)
    }
}
