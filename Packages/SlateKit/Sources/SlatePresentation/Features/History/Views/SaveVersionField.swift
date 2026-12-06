import SwiftUI
import SlateUI

struct SaveVersionField: View {
    let onSave: (String) async -> Bool

    @State private var name = ""
    @State private var isSaving = false
    @FocusState private var isFocused: Bool

    var body: some View {
        HStack(spacing: TokenSpacing.s) {
            TextField("Name this version", text: $name)
                .focused($isFocused)
                .blockField(isFocused: isFocused)
                .overlay {
                    RoundedRectangle(cornerRadius: TokenRadius.control, style: .continuous)
                        .fill(TokenColor.cardFill)
                        .allowsHitTesting(false)
                }
                .onSubmit(save)
                .accessibilityLabel("Version name")
            BlockButton("Save Version", action: save)
                .disabled(name.trimmingCharacters(in: .whitespaces).isEmpty || isSaving)
        }
    }

    private func save() {
        guard isSaving == false else { return }
        isSaving = true
        Task {
            if await onSave(name) { name = "" }
            isSaving = false
        }
    }
}

#Preview("Light") {
    SaveVersionField { _ in true }
        .padding()
        .frame(width: 320)
        .background(TokenColor.page)
        .preferredColorScheme(.light)
}

#Preview("Dark") {
    SaveVersionField { _ in true }
        .padding()
        .frame(width: 320)
        .background(TokenColor.page)
        .preferredColorScheme(.dark)
}
