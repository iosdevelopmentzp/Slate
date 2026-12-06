import SwiftUI
import SlateDomain
import SlateUI

struct UpdateDetails: View {
    let state: UpdateStore.State
    let log: String
    let onUpdate: () -> Void

    var body: some View {
        BlockPopover(title: UpdateBadgeMapper.detailsTitle(for: state)) {
            switch state {
            case .available(let commits):
                VStack(alignment: .leading, spacing: TokenSpacing.xs) {
                    ForEach(UpdateBadgeMapper.lines(of: commits), id: \.self) { line in
                        HStack(alignment: .firstTextBaseline, spacing: TokenSpacing.s) {
                            Text("•")
                                .foregroundStyle(TokenColor.textTertiary)
                                .accessibilityHidden(true)
                            Text(line)
                                .foregroundStyle(TokenColor.textPrimary)
                        }
                        .font(TokenFont.body)
                    }
                }
                Text("Slate builds the new version first and closes only to install it.")
                    .font(TokenFont.secondary)
                    .foregroundStyle(TokenColor.textSecondary)
                BlockButton("Update Now", role: .primary, action: onUpdate)
            case .failed(let message):
                Text(message)
                    .font(TokenFont.body)
                    .foregroundStyle(TokenColor.textPrimary)
                ScrollView {
                    Text(UpdateBadgeMapper.logText(log))
                        .font(TokenFont.mono)
                        .foregroundStyle(TokenColor.textSecondary)
                        .textSelection(.enabled)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(TokenSpacing.m)
                }
                .frame(height: TokenLayout.popoverNarrow / 2)
                .background(TokenColor.cardFill, in: RoundedRectangle(cornerRadius: TokenRadius.row, style: .continuous))
                BlockButton("Try Again", role: .primary, action: onUpdate)
            case .idle, .running:
                EmptyView()
            }
        }
    }
}

#Preview("Available") {
    UpdateDetails(state: .available([UpdateCommit(hash: "a1b2c3d", subject: "feat(editor): callouts"), UpdateCommit(hash: "b2c3d4e", subject: "fix: the list keeps its place")]), log: "", onUpdate: {})
        .preferredColorScheme(.light)
}

#Preview("Failed, dark") {
    UpdateDetails(state: .failed("The build failed."), log: "error: something went wrong", onUpdate: {})
        .preferredColorScheme(.dark)
}
