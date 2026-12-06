import SwiftUI
import SlateUI

struct FileHeaderBlock: View {
    let lines: [String]

    var body: some View {
        Text(lines.joined(separator: "\n"))
            .font(TokenFont.mono)
            .foregroundStyle(TokenColor.textSecondary)
            .textSelection(.enabled)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, TokenSpacing.l)
            .padding(.vertical, TokenSpacing.m)
            .background(TokenColor.cardFill, in: RoundedRectangle(cornerRadius: TokenRadius.row, style: .continuous))
            .accessibilityLabel("File header")
    }
}

#Preview("Light") {
    FileHeaderBlock(lines: ["aliases:", "  - Trip", "cssclass: wide"])
        .padding()
        .frame(width: 480)
        .preferredColorScheme(.light)
}

#Preview("Dark") {
    FileHeaderBlock(lines: ["aliases:", "  - Trip", "cssclass: wide"])
        .padding()
        .frame(width: 480)
        .preferredColorScheme(.dark)
}
