import Foundation
import Testing
@testable import SlateUI

@Suite struct ListDateFormTests {
    private let calendar: Calendar = {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "UTC") ?? .gmt
        return calendar
    }()

    private func date(_ year: Int, _ month: Int, _ day: Int, _ hour: Int = 12) -> Date {
        calendar.date(from: DateComponents(year: year, month: month, day: day, hour: hour)) ?? .distantPast
    }

    private var now: Date {
        date(2026, 12, 6, 15)
    }

    @Test func todayShowsTheTime() {
        #expect(ListDateForm.form(for: date(2026, 12, 6, 0), now: now, calendar: calendar) == .time)
        #expect(ListDateForm.form(for: date(2026, 12, 6, 23), now: now, calendar: calendar) == .time)
    }

    @Test func theLastSixDaysShowTheWeekday() {
        #expect(ListDateForm.form(for: date(2026, 12, 5, 23), now: now, calendar: calendar) == .weekday)
        #expect(ListDateForm.form(for: date(2026, 11, 30, 0), now: now, calendar: calendar) == .weekday)
    }

    @Test func aWeekAgoAndOlderShowTheDate() {
        #expect(ListDateForm.form(for: date(2026, 11, 29, 23), now: now, calendar: calendar) == .date)
        #expect(ListDateForm.form(for: date(2026, 1, 1), now: now, calendar: calendar) == .date)
    }

    @Test func anotherYearShowsTheYear() {
        #expect(ListDateForm.form(for: date(2025, 12, 31), now: now, calendar: calendar) == .dateWithYear)
    }

    @Test func aDateAfterNowCountsAsToday() {
        #expect(ListDateForm.form(for: date(2026, 12, 8), now: now, calendar: calendar) == .time)
    }

    @Test func daysCountCalendarDaysNotHours() {
        #expect(ListDateForm.daysBefore(date(2026, 12, 6, 1), of: date(2026, 12, 5, 23), calendar: calendar) == 1)
        #expect(ListDateForm.daysBefore(now, of: now, calendar: calendar) == 0)
    }

    @Test func textChangesOnlyWithTheForm() {
        let morning = ListDate.text(date(2026, 12, 3, 9), now: date(2026, 12, 6, 8), calendar: calendar)
        let evening = ListDate.text(date(2026, 12, 3, 9), now: date(2026, 12, 6, 22), calendar: calendar)

        #expect(morning == evening)
        #expect(morning.isEmpty == false)
    }
}
