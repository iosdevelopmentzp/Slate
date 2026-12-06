import SwiftUI
import SlateUI

struct BacklinksView: View {
    @Environment(BacklinksStore.self) private var store

    @State private var rows: [BacklinkRowModel] = []

    var body: some View {
        BlockPopover(title: BacklinkRowMapper.title) {
            if rows.isEmpty {
                BlockEmpty(systemImage: "link", title: BacklinkRowMapper.emptyTitle, size: .compact)
            } else {
                PopoverScrollList(rows, spacing: TokenSpacing.xxs) { row in
                    BacklinkRow(model: row)
                }
            }
        }
        .onChange(of: store.backlinks, initial: true) { _, backlinks in
            rows = BacklinkRowMapper.models(for: backlinks)
        }
    }
}

#Preview("Light") {
    BacklinksView()
        .previewEnvironment()
        .preferredColorScheme(.light)
}

#Preview("Dark") {
    BacklinksView()
        .previewEnvironment()
        .preferredColorScheme(.dark)
}
