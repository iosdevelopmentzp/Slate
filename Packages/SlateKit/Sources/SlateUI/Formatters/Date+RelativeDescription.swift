import Foundation

package extension Date {

    var relativeDescription: String {
        relativeDescription(to: .now)
    }

    func relativeDescription(to now: Date) -> String {
        Self.relativeFormatter.localizedString(for: self, relativeTo: now)
    }

    private static let relativeFormatter: RelativeDateTimeFormatter = {
        let formatter = RelativeDateTimeFormatter()
        formatter.unitsStyle = .abbreviated
        formatter.dateTimeStyle = .named
        return formatter
    }()
}
