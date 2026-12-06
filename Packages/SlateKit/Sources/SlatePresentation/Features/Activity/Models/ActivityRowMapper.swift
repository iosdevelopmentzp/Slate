import Foundation
import SlateDomain
import SlateUI

enum ActivityRowMapper {
    static func models(for events: [ActivityEvent], now: Date) -> [ActivityRowModel] {
        events.map { model(for: $0, now: now) }
    }

    static func model(for event: ActivityEvent, now: Date) -> ActivityRowModel {
        ActivityRowModel(
            id: event.id,
            title: event.title,
            detail: event.detail,
            date: event.date.relativeDescription(to: now),
            systemImage: icon(for: event.outcome),
            tint: tint(for: event.outcome)
        )
    }

    static func icon(for outcome: ActivityEvent.Outcome) -> String {
        switch outcome {
        case .success: "checkmark.circle.fill"
        case .failure: "exclamationmark.triangle.fill"
        case .info: "info.circle.fill"
        }
    }

    static func tint(for outcome: ActivityEvent.Outcome) -> Tint {
        switch outcome {
        case .success: .green
        case .failure: .orange
        case .info: .blue
        }
    }
}
