import SwiftUI
import SlateDomain
import SlateUI

struct UpdateButton: View {
    @Environment(UpdateStore.self) private var store
    @State private var showsDetails = false

    var body: some View {
        if store.state != .idle {
            row
                .popover(isPresented: $showsDetails, arrowEdge: .trailing) {
                    UpdateDetails(state: store.state, log: store.log) {
                        showsDetails = false
                        Task { await store.update() }
                    }
                    .task { await store.loadLog() }
                }
        }
    }

    @ViewBuilder
    private var row: some View {
        if UpdateBadgeMapper.ticks(store.state) {
            TimelineView(.periodic(from: .now, by: 1)) { context in
                label(now: context.date)
            }
        } else {
            label(now: .now)
        }
    }

    private func label(now: Date) -> some View {
        let title = UpdateBadgeMapper.title(for: store.state, now: now) ?? ""
        return BlockRow {
            HStack(spacing: TokenSpacing.xs) {
                FolderDisclosureSlot(disclosure: .empty, onToggle: {})
                mark
                    .frame(width: TokenLayout.iconColumn)
                    .accessibilityHidden(true)
                Text(title)
                    .font(TokenFont.body)
                    .foregroundStyle(TokenColor.textPrimary)
                    .lineLimit(1)
                    .hintWhenTruncated(title)
            }
        }
        .onTapGesture { openDetails() }
        .hint(UpdateBadgeMapper.hint(for: store.state))
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(title)
        .accessibilityAddTraits(.isButton)
        .accessibilityAction { openDetails() }
    }

    @ViewBuilder
    private var mark: some View {
        switch UpdateBadgeMapper.mark(for: store.state) {
        case .none:
            EmptyView()
        case .dot:
            Circle()
                .fill(TokenColor.accent)
                .frame(width: FolderRowLayout.dot, height: FolderRowLayout.dot)
        case .progress:
            ProgressView()
                .controlSize(.mini)
        case .warning:
            Image(systemName: "exclamationmark.triangle.fill")
                .font(TokenFont.iconSmall)
                .foregroundStyle(TokenColor.warning)
        }
    }

    private func openDetails() {
        guard UpdateBadgeMapper.opensDetails(store.state) else { return }
        showsDetails = true
    }
}

#Preview {
    UpdateButton()
        .frame(width: 240)
        .previewEnvironment()
}
