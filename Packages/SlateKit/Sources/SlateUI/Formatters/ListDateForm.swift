import Foundation

package nonisolated enum ListDateForm: Equatable, Sendable {
    case time
    case weekday
    case date
    case dateWithYear

    package static let weekDays = 7

    package static func form(for date: Date, now: Date, calendar: Calendar) -> ListDateForm {
        let days = daysBefore(now, of: date, calendar: calendar)
        if days <= 0 { return .time }
        if days < weekDays { return .weekday }
        let sameYear = calendar.component(.year, from: date) == calendar.component(.year, from: now)
        return sameYear ? .date : .dateWithYear
    }

    package static func daysBefore(_ now: Date, of date: Date, calendar: Calendar) -> Int {
        let start = calendar.startOfDay(for: date)
        let today = calendar.startOfDay(for: now)
        return calendar.dateComponents([.day], from: start, to: today).day ?? 0
    }
}
