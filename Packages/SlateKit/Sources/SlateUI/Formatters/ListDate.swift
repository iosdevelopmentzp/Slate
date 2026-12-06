import Foundation

package nonisolated enum ListDate {

    package static func text(_ date: Date, now: Date, calendar: Calendar) -> String {
        var style = style(for: ListDateForm.form(for: date, now: now, calendar: calendar))
        style.calendar = calendar
        style.timeZone = calendar.timeZone
        return date.formatted(style)
    }

    private static func style(for form: ListDateForm) -> Date.FormatStyle {
        switch form {
        case .time: time
        case .weekday: weekday
        case .date: day
        case .dateWithYear: dayWithYear
        }
    }

    private static let time = Date.FormatStyle(date: .omitted, time: .shortened)
    private static let weekday = Date.FormatStyle().weekday(.wide)
    private static let day = Date.FormatStyle().day().month(.abbreviated)
    private static let dayWithYear = Date.FormatStyle().day().month(.abbreviated).year()
}
