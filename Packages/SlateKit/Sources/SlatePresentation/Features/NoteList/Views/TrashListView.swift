import SwiftUI
import SlateDomain
import SlateUI

struct TrashListView: View {
    @Environment(NoteListStore.self) private var store
    @Environment(SettingsStore.self) private var settings
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        let items = store.visibleTrash
        VStack(spacing: 0) {
            if items.isEmpty, store.filterText.isEmpty {
                BlockEmpty(systemImage: "trash", title: "The Trash is empty.")
            } else if items.isEmpty {
                BlockEmpty(systemImage: "magnifyingglass", title: "No notes match.", actionTitle: "Clear Search", size: .compact) {
                    store.filterText = ""
                }
                Spacer(minLength: 0)
            } else {
                list(items)
            }
            Text("Notes are removed from the Trash after \(settings.trashRetentionDays) days.")
                .font(TokenFont.meta)
                .foregroundStyle(TokenColor.textSecondary)
                .frame(maxWidth: .infinity)
                .padding(.vertical, TokenSpacing.m)
        }
    }

    private func list(_ items: [TrashItem]) -> some View {
        let now = store.now()
        let calendar = store.calendar
        return ScrollViewReader { proxy in
            ScrollView {
                LazyVStack(spacing: TokenSpacing.s) {
                    ForEach(items, id: \.path) { item in
                        TrashRow(model: TrashRowMapper.model(for: item, now: now, calendar: calendar))
                    }
                }
                .padding(.horizontal, TokenSpacing.l)
                .padding(.bottom, TokenSpacing.l)
                .animation(TokenMotion.reveal(reduceMotion: reduceMotion), value: items.map(\.path))
            }
            .background(ShellKeyScroll(proxy: proxy, column: .list))
        }
    }
}

#Preview("Light") {
    TrashListView()
        .previewEnvironment()
        .frame(width: 320, height: 400)
        .background(TokenColor.planeList)
        .preferredColorScheme(.light)
}

#Preview("Dark") {
    TrashListView()
        .previewEnvironment()
        .frame(width: 320, height: 400)
        .background(TokenColor.planeList)
        .preferredColorScheme(.dark)
}
