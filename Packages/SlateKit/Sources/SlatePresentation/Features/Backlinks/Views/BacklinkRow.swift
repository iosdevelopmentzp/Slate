import SwiftUI
import SlateDomain
import SlateUI

struct BacklinkRow: View {
    let model: BacklinkRowModel

    @Environment(BacklinksStore.self) private var store

    var body: some View {
        BlockRow(height: nil) {
            HStack(alignment: .firstTextBaseline, spacing: TokenSpacing.xs) {
                Image(systemName: "doc.text")
                    .font(TokenFont.iconColumn)
                    .foregroundStyle(TokenColor.textSecondary)
                    .frame(width: TokenLayout.iconColumn)
                    .accessibilityHidden(true)
                VStack(alignment: .leading, spacing: TokenSpacing.xxs) {
                    HStack(spacing: TokenSpacing.s) {
                        Text(model.title)
                            .font(TokenFont.rowTitle)
                            .foregroundStyle(TokenColor.textPrimary)
                            .lineLimit(1)
                        Spacer(minLength: TokenSpacing.m)
                        Text(model.folder)
                            .font(TokenFont.meta)
                            .foregroundStyle(TokenColor.textTertiary)
                            .lineLimit(1)
                            .truncationMode(.middle)
                    }
                    if model.context.isEmpty == false {
                        Text(model.context)
                            .font(TokenFont.secondary)
                            .foregroundStyle(TokenColor.textSecondary)
                            .lineLimit(2)
                    }
                }
            }
            .padding(.vertical, TokenSpacing.m)
        }
        .onTapGesture { store.open(model.id) }
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(model.title). \(model.context)")
        .accessibilityAddTraits(.isButton)
        .accessibilityAction { store.open(model.id) }
    }
}

#Preview("Light") {
    BacklinkRow(model: .preview)
        .frame(width: 368)
        .padding()
        .previewEnvironment()
        .preferredColorScheme(.light)
}

#Preview("Dark") {
    BacklinkRow(model: .preview)
        .frame(width: 368)
        .padding()
        .previewEnvironment()
        .preferredColorScheme(.dark)
}
