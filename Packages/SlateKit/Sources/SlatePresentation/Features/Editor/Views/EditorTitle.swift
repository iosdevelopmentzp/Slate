import SwiftUI
import SlateUI

struct EditorTitle: View {
    let isOpaque: Bool

    @Environment(EditorStore.self) private var editor
    @FocusState private var isFocused: Bool

    var body: some View {
        TextField("Title", text: title, axis: .vertical)
            .textFieldStyle(.plain)
            .font(TokenFont.pageTitle)
            .foregroundStyle(TokenColor.textPrimary)
            .lineLimit(1...2)
            .focused($isFocused)
            .onSubmit { editor.submitTitle() }
            .disabled(isOpaque)
            .simultaneousGesture(TapGesture().modifiers(.option).onEnded { editor.copyPath() })
            .accessibilityLabel("Title")
            .onChange(of: editor.titleFocusToken) {
                isFocused = true
            }
            .onChange(of: isFocused) { wasFocused, isFocused in
                guard wasFocused, isFocused == false else { return }
                editor.titleEditingEnded()
            }
    }

    private var title: Binding<String> {
        Binding(get: { editor.titleFieldText }, set: { editor.editTitle($0) })
    }
}

#Preview("Light") {
    EditorTitle(isOpaque: false)
        .previewEnvironment()
        .padding()
        .frame(width: 480)
        .preferredColorScheme(.light)
}

#Preview("Dark") {
    EditorTitle(isOpaque: false)
        .previewEnvironment()
        .padding()
        .frame(width: 480)
        .preferredColorScheme(.dark)
}
