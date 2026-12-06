import SwiftUI
import SlateDomain
import SlateUI

struct ActivityView: View {
    @Environment(ActivityLog.self) private var activity

    @State private var rows: [ActivityRowModel] = []

    var body: some View {
        BlockPopover(title: "Activity") {
            if rows.isEmpty {
                BlockEmpty(systemImage: "checkmark.circle", title: "Nothing went wrong lately.", size: .compact)
            } else {
                PopoverScrollList(rows, spacing: TokenSpacing.xxs) { row in
                    ActivityRow(model: row)
                }
                HStack {
                    Spacer()
                    BlockButton("Clear", size: .small) { activity.clear() }
                }
            }
        }
        .onChange(of: activity.events, initial: true) { _, events in
            rows = ActivityRowMapper.models(for: events, now: .now)
        }
    }
}

#Preview("Light") {
    ActivityView()
        .previewEnvironment()
        .preferredColorScheme(.light)
}

#Preview("Dark") {
    ActivityView()
        .previewEnvironment()
        .preferredColorScheme(.dark)
}
