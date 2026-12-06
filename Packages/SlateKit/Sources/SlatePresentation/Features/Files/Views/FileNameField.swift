import AppKit
import SwiftUI
import SlateUI

struct FileNameField: View {
    @Binding var name: String
    let onCommit: () -> Void
    let onCancel: () -> Void

    @FocusState private var isFocused: Bool

    var body: some View {
        TextField("File name", text: $name)
            .focused($isFocused)
            .onSubmit(onCommit)
            .onExitCommand(perform: onCancel)
            .accessibilityLabel("File name")
            .blockField(isFocused: isFocused)
            .frame(minHeight: TokenLayout.compactRowHeight)
            .onAppear { isFocused = true }
            .onChange(of: isFocused) { wasFocused, focused in
                if wasFocused, focused == false { onCommit() }
            }
    }
}

#Preview("Light") {
    FileNameField(name: .constant("crash.log"), onCommit: {}, onCancel: {})
        .padding(TokenSpacing.l)
        .frame(width: 320)
        .background(TokenColor.planeList)
        .preferredColorScheme(.light)
}

#Preview("Dark") {
    FileNameField(name: .constant("crash.log"), onCommit: {}, onCancel: {})
        .padding(TokenSpacing.l)
        .frame(width: 320)
        .background(TokenColor.planeList)
        .preferredColorScheme(.dark)
}
