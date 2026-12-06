import SwiftUI
import SlateUI

struct EditorHeaderLinesButton: View {
    let text: String
    let isOpaque: Bool
    let page: EditorPageState

    var body: some View {
        Button {
            page.showsFileHeader.toggle()
        } label: {
            HStack(spacing: TokenSpacing.xxs) {
                Text(text)
                Image(systemName: "chevron.right")
                    .font(TokenFont.meta)
                    .rotationEffect(.degrees(page.showsFileHeader ? 90 : 0))
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .pointerStyle(.link)
        .fixedSize()
        .hint(isOpaque ? "Slate does not edit this header and keeps it as it is. Change it in another app." : "Fields Slate does not use. Slate keeps them as they are.")
        .accessibilityLabel(page.showsFileHeader ? "Hide the file header" : "Show the file header")
    }
}

#Preview("Light") {
    EditorHeaderLinesButton(text: "2 extra header lines", isOpaque: false, page: EditorPageState())
        .padding()
        .preferredColorScheme(.light)
}

#Preview("Dark") {
    EditorHeaderLinesButton(text: "2 extra header lines", isOpaque: true, page: EditorPageState())
        .padding()
        .preferredColorScheme(.dark)
}
