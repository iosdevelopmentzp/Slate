import SwiftUI
import SlateUI

struct VersionRow<Trailing: View>: View {
    let model: VersionRowModel
    let isSelected: Bool
    private let trailing: Trailing

    init(model: VersionRowModel, isSelected: Bool, @ViewBuilder trailing: () -> Trailing) {
        self.model = model
        self.isSelected = isSelected
        self.trailing = trailing()
    }

    var body: some View {
        BlockRow(isSelected: isSelected, height: nil) {
            HStack(spacing: TokenSpacing.s) {
                VStack(alignment: .leading, spacing: TokenSpacing.xxs) {
                    HStack(spacing: TokenSpacing.xs) {
                        if model.isNamed {
                            Image(systemName: "bookmark.fill")
                                .font(TokenFont.meta)
                                .foregroundStyle(TokenColor.accent)
                                .accessibilityHidden(true)
                        }
                        Text(model.title)
                            .font(model.isNamed ? TokenFont.rowTitle : TokenFont.body)
                            .foregroundStyle(TokenColor.textPrimary)
                            .lineLimit(1)
                    }
                    Text(model.detail)
                        .font(TokenFont.meta)
                        .foregroundStyle(TokenColor.textSecondary)
                        .lineLimit(1)
                }
                Spacer(minLength: TokenSpacing.xs)
                if let badge = model.badge {
                    BlockChip(badge.text, systemImage: badge.systemImage, tint: badge.tint.color)
                }
            }
            .padding(.vertical, TokenSpacing.s)
        } trailing: {
            trailing
        }
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(isSelected ? [.isButton, .isSelected] : .isButton)
    }
}

extension VersionRow where Trailing == EmptyView {

    init(model: VersionRowModel, isSelected: Bool) {
        self.init(model: model, isSelected: isSelected) {
            EmptyView()
        }
    }
}

#Preview("Light") {
    VStack(spacing: TokenSpacing.xxs) {
        VersionRow(model: .preview, isSelected: true)
        VersionRow(model: VersionRowModel(id: "b", title: "2 hr. ago", detail: "Oct 18, 2026 at 08:02", isNamed: false, badge: VersionRowMapper.agentBadge), isSelected: false)
    }
    .padding()
    .frame(width: 260)
    .preferredColorScheme(.light)
}

#Preview("Dark") {
    VStack(spacing: TokenSpacing.xxs) {
        VersionRow(model: .preview, isSelected: true)
        VersionRow(model: VersionRowModel(id: "b", title: "2 hr. ago", detail: "Oct 18, 2026 at 08:02", isNamed: false, badge: VersionRowMapper.agentBadge), isSelected: false)
    }
    .padding()
    .frame(width: 260)
    .preferredColorScheme(.dark)
}
