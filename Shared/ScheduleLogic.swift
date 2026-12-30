import Foundation

struct DailyPlan {
    let date: Date
    let day: SchoolDay
    let offset: Int
    let lessons: [Lesson]

    var heading: String {
        switch offset {
        case 0: return "Сегодня"
        case 1: return "Завтра"
        default: return day.title
        }
    }

    var dateText: String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "ru_RU")
        formatter.dateFormat = "d MMM"
        return formatter.string(from: date)
    }
}

enum ScheduleLogic {
    static func minutes(at date: Date, calendar: Calendar = .current) -> Int {
        let components = calendar.dateComponents([.hour, .minute], from: date)
        return (components.hour ?? 0) * 60 + (components.minute ?? 0)
    }

    // Show unfinished lessons today; if there are none, find the next school day.
    static func plan(at date: Date, schedule: ScheduleData, calendar: Calendar = .current) -> DailyPlan? {
        let base = calendar.startOfDay(for: date)
        let nowMinutes = minutes(at: date, calendar: calendar)

        for offset in 0...7 {
            guard let dayDate = calendar.date(byAdding: .day, value: offset, to: base) else { continue }
            let day = SchoolDay.of(dayDate, calendar: calendar)
            let lessons = schedule.lessons(on: day).filter {
                offset > 0 || $0.endMinute > nowMinutes
            }
            if !lessons.isEmpty {
                return DailyPlan(date: dayDate, day: day, offset: offset, lessons: lessons)
            }
        }
        return nil
    }

    static func isRunning(_ lesson: Lesson, plan: DailyPlan, at date: Date,
                          calendar: Calendar = .current) -> Bool {
        guard calendar.isDate(plan.date, inSameDayAs: date) else { return false }
        let current = minutes(at: date, calendar: calendar)
        return lesson.startMinute <= current && current < lesson.endMinute
    }

    // Schedule refreshes at midnight and all start/end boundaries over the next 48 hours.
    // WidgetKit retains control over the actual refresh time.
    static func entryDates(after now: Date, schedule: ScheduleData,
                           calendar: Calendar = .current) -> [Date] {
        let base = calendar.startOfDay(for: now)
        var dates: Set<Date> = [now]
        for offset in 0...2 {
            guard let dayDate = calendar.date(byAdding: .day, value: offset, to: base) else { continue }
            if dayDate > now { dates.insert(dayDate) }
            let day = SchoolDay.of(dayDate, calendar: calendar)
            for lesson in schedule.lessons(on: day) {
                for minute in [lesson.startMinute, lesson.endMinute] {
                    guard let event = calendar.date(bySettingHour: minute / 60,
                                                    minute: minute % 60,
                                                    second: 0, of: dayDate),
                          event > now,
                          calendar.isDate(event, inSameDayAs: dayDate) else { continue }
                    dates.insert(event)
                }
            }
        }
        return dates.sorted()
    }
}
