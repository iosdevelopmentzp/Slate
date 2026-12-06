import SwiftUI

package struct BlockField: ViewModifier {
    package let isFocused: Bool

    package init(isFocused: Bool) {
        self.isFocused = isFocused
    }

    package func body(content: Content) -> some View {
        content
            .textFieldStyle(.plain)
            .font(TokenFont.body)
            .padding(.horizontal, TokenSpacing.m)
            .frame(height: TokenLayout.fieldHeight)
            .background(TokenColor.page, in: shape)
            .overlay(shape.strokeBorder(isFocused ? TokenColor.accent : Color.clear, lineWidth: TokenColor.focusRingWidth))
    }

    private var shape: RoundedRectangle {
        RoundedRectangle(cornerRadius: TokenRadius.control, style: .continuous)
    }
}

#Preview("Light") {
    BlockFieldPreview()
        .preferredColorScheme(.light)
}

#Preview("Dark") {
    BlockFieldPreview()
        .preferredColorScheme(.dark)
}

private struct BlockFieldPreview: View {
    @State private var name = "Ideas"
    @State private var query = ""

    var body: some View {
        VStack(spacing: TokenSpacing.m) {
            TextField("Search in Notes", text: $query)
                .blockField(isFocused: false)
            TextField("Folder name", text: $name)
                .blockField(isFocused: true)
            TextField("Disabled", text: $query)
                .blockField(isFocused: false)
                .disabled(true)
        }
        .padding(TokenSpacing.xl)
        .frame(width: 300)
        .background(TokenColor.planeList)
    }
}
