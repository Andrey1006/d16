import Foundation

struct MNClock {
    static func mnMoment(day: Date, minute: Int) -> Date {
        if let mnMoment = Calendar.current.date(bySettingHour: minute / 60, minute: minute % 60, second: 0, of: day) {
            return mnMoment
        }
        return day
    }

    static func mnDay(_ mnDate: Date, plus: Int) -> Date {
        let mnStart = Calendar.current.startOfDay(for: mnDate)
        if let mnShifted = Calendar.current.date(byAdding: .day, value: plus, to: mnStart) {
            return mnShifted
        }
        return mnStart
    }

    static func mnMinute(of mnDate: Date) -> Int {
        return Calendar.current.component(.hour, from: mnDate) * 60 + Calendar.current.component(.minute, from: mnDate)
    }

    static func mnNights(from: Date, to: Date) -> Int {
        let mnStart = Calendar.current.startOfDay(for: from)
        let mnEnd = Calendar.current.startOfDay(for: to)
        if let mnDays = Calendar.current.dateComponents([.day], from: mnStart, to: mnEnd).day {
            return mnDays
        }
        return 0
    }

    static func mnTimeText(minute: Int) -> String {
        return mnMoment(day: Date(), minute: minute).formatted(date: .omitted, time: .shortened)
    }

    static func mnDayText(_ mnDate: Date) -> String {
        return mnDate.formatted(.dateTime.day().month(.abbreviated))
    }

    static func mnStampText(_ mnDate: Date) -> String {
        return mnDate.formatted(date: .abbreviated, time: .shortened)
    }

    static func mnGapText(from: Date, to: Date) -> String {
        let mnMinutes = max(Int(to.timeIntervalSince(from) / 60), 0)
        let mnHours = mnMinutes / 60
        if (mnHours >= 24) {
            return String(format: MNWords.mnLine("clock.gap.days"), mnHours / 24, mnHours % 24)
        }
        return String(format: MNWords.mnLine("clock.gap.hours"), mnHours, mnMinutes % 60)
    }
}
