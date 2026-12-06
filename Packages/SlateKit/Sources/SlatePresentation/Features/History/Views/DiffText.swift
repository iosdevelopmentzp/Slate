import SwiftUI
import SlateDomain
import SlateUI

struct DiffText: View {
    let lines: [DiffLine]

    var body: some View {
        LazyVStack(alignment: .leading, spacing: 0) {
            ForEach(lines.indices, id: \.self) { index in
                row(lines[index])
            }
        }
        .textSelection(.enabled)
    }

    private func row(_ line: DiffLine) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: TokenSpacing.s) {
            Text(mark(line.kind))
                .foregroundStyle(tint(line.kind))
                .frame(width: TokenSpacing.m)
                .accessibilityHidden(true)
            Text(line.text.isEmpty ? " " : line.text)
                .foregroundStyle(line.kind == .same ? TokenColor.textSecondary : TokenColor.textPrimary)
                .strikethrough(line.kind == .removed, color: tint(.removed))
                .frame(maxWidth: .infinity, alignment: .leading)
        }
        .font(TokenFont.mono)
        .padding(.horizontal, TokenSpacing.s)
        .background(line.kind == .same ? Color.clear : tint(line.kind).opacity(TokenColor.tintFillOpacity))
        .accessibilityLabel(label(line))
    }

    private func mark(_ kind: DiffLine.Kind) -> String {
        switch kind {
        case .same: " "
        case .added: "+"
        case .removed: "−"
        }
    }

    private func tint(_ kind: DiffLine.Kind) -> Color {
        switch kind {
        case .same: TokenColor.textSecondary
        case .added: TokenColor.success
        case .removed: TokenColor.danger
        }
    }

    private func label(_ line: DiffLine) -> String {
        switch line.kind {
        case .same: line.text
        case .added: "Added: \(line.text)"
        case .removed: "Removed: \(line.text)"
        }
    }
}

#Preview("Light") {
    DiffText(lines: [DiffLine(.same, "## Plan"), DiffLine(.removed, "- [ ] old step"), DiffLine(.added, "- [x] new step")])
        .padding()
        .frame(width: 360)
        .preferredColorScheme(.light)
}

#Preview("Dark") {
    DiffText(lines: [DiffLine(.same, "## Plan"), DiffLine(.removed, "- [ ] old step"), DiffLine(.added, "- [x] new step")])
        .padding()
        .frame(width: 360)
        .preferredColorScheme(.dark)
}
