import SwiftUI
import SlateUI

struct ActivityRow: View {
    let model: ActivityRowModel

    @Environment(Toaster.self) private var toaster

    var body: some View {
        BlockRow(height: nil) {
            HStack(alignment: .firstTextBaseline, spacing: TokenSpacing.xs) {
                Image(systemName: model.systemImage)
                    .font(TokenFont.iconColumn)
                    .foregroundStyle(model.tint.color)
                    .frame(width: TokenLayout.iconColumn)
                    .accessibilityHidden(true)
                VStack(alignment: .leading, spacing: TokenSpacing.xxs) {
                    HStack(alignment: .firstTextBaseline, spacing: TokenSpacing.s) {
                        Text(model.title)
                            .font(TokenFont.rowTitle)
                            .foregroundStyle(TokenColor.textPrimary)
                            .lineLimit(2)
                        Spacer(minLength: TokenSpacing.xs)
                        Text(model.date)
                            .font(TokenFont.meta)
                            .foregroundStyle(TokenColor.textSecondary)
                    }
                    if model.detail.isEmpty == false {
                        Text(model.detail)
                            .font(TokenFont.secondary)
                            .foregroundStyle(TokenColor.textSecondary)
                            .lineLimit(4)
                            .textSelection(.enabled)
                    }
                }
            }
            .padding(.vertical, TokenSpacing.m)
        }
        .contextMenu {
            Button("Copy", systemImage: "doc.on.doc") {
                toaster.copy(model.copyText, label: "Message")
            }
        }
    }
}

#Preview("Light") {
    ActivityRow(model: .preview)
        .frame(width: 368)
        .padding()
        .previewEnvironment()
        .preferredColorScheme(.light)
}

#Preview("Dark") {
    ActivityRow(model: .preview)
        .frame(width: 368)
        .padding()
        .previewEnvironment()
        .preferredColorScheme(.dark)
}
