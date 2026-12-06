import SwiftUI
import SlateUI

struct RootView: View {
    @Environment(WindowLayout.self) private var layout

    var body: some View {
        ShellColumns()
            .ignoresSafeArea()
            .background(ShellShortcuts())
            .background(ShellKeys())
            .overlay {
                ShellHints()
            }
            .modifier(WindowFrame(layout: layout))
            .modifier(ShellObservers())
    }
}

#Preview("Light") {
    RootView()
        .previewEnvironment()
        .frame(width: 1040, height: 680)
        .preferredColorScheme(.light)
}

#Preview("Dark") {
    RootView()
        .previewEnvironment()
        .frame(width: 1040, height: 680)
        .preferredColorScheme(.dark)
}
