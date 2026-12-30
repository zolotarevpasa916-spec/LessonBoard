import Foundation

@main
struct ScheduleLogicTests {
    static func main() throws {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(secondsFromGMT: 0)!

        func time(_ day: Int, _ hour: Int, _ minute: Int) -> Date {
            calendar.date(from: DateComponents(year: 2026, month: 12, day: day,
                                                hour: hour, minute: minute))!
        }

        // Monday 28 Dec 2026 and Tuesday 29 Dec 2026.
        let math = Lesson(title: "Математика", room: "205", startMinute: 510, endMinute: 555)
        let physics = Lesson(title: "Физика", room: "108", startMinute: 565, endMinute: 610)
        let history = Lesson(title: "История", startMinute: 540, endMinute: 585)
        var schedule = ScheduleData()

        precondition(SchoolDay.of(time(28, 8, 0), calendar: calendar) == .monday)
        precondition(ScheduleLogic.plan(at: time(28, 8, 0), schedule: schedule, calendar: calendar) == nil)

        schedule.upsert(physics, on: .monday)
        schedule.upsert(math, on: .monday)
        schedule.upsert(history, on: .tuesday)
        precondition(schedule.lessons(on: .monday).map(\.id) == [math.id, physics.id])

        let running = ScheduleLogic.plan(at: time(28, 8, 30), schedule: schedule, calendar: calendar)!
        precondition(running.offset == 0 && running.lessons.count == 2)
        precondition(ScheduleLogic.isRunning(math, plan: running, at: time(28, 8, 30), calendar: calendar))
        precondition(!ScheduleLogic.isRunning(physics, plan: running, at: time(28, 8, 30), calendar: calendar))

        let between = ScheduleLogic.plan(at: time(28, 9, 15), schedule: schedule, calendar: calendar)!
        precondition(between.lessons.map(\.id) == [physics.id])

        let tomorrow = ScheduleLogic.plan(at: time(28, 16, 0), schedule: schedule, calendar: calendar)!
        precondition(tomorrow.offset == 1 && tomorrow.lessons.first?.id == history.id)

        let dates = ScheduleLogic.entryDates(after: time(28, 8, 0), schedule: schedule, calendar: calendar)
        precondition(dates.first == time(28, 8, 0))
        precondition(dates.contains(time(28, 8, 30)))
        precondition(dates.contains(time(28, 9, 15)))
        precondition(dates.contains(time(29, 0, 0)))
        precondition(dates == dates.sorted())

        var edited = math
        edited.title = "Алгебра"
        schedule.upsert(edited, on: .monday)
        precondition(schedule.lessons(on: .monday).count == 2)
        precondition(schedule.lessons(on: .monday).first?.title == "Алгебра")

        schedule.theme = .dark
        let serialized = try JSONEncoder().encode(schedule)
        let restored = try JSONDecoder().decode(ScheduleData.self, from: serialized)
        precondition(restored == schedule)
        precondition(restored.theme == .dark)

        schedule.remove(ids: [math.id, physics.id], on: .monday)
        precondition(schedule.lessons(on: .monday).isEmpty)
        let nextWeek = ScheduleLogic.plan(at: time(29, 19, 0), schedule: schedule, calendar: calendar)!
        precondition(nextWeek.offset == 7 && nextWeek.day == .tuesday)

        let invalid = Lesson(title: "Ошибка", startMinute: 600, endMinute: 500)
        schedule.upsert(invalid, on: .monday)
        precondition(schedule.lessons(on: .monday).isEmpty)

        print("PASS: sorting, update, removal, validation, active lesson, next day, next week, timeline, serialization.")
    }
}
