import Foundation

enum SchoolDay: Int, CaseIterable, Codable, Identifiable {
    case monday = 2, tuesday = 3, wednesday = 4, thursday = 5
    case friday = 6, saturday = 7, sunday = 1

    var id: Int { rawValue }
    var key: String { String(rawValue) }

    var title: String {
        switch self {
        case .monday: return "Понедельник"
        case .tuesday: return "Вторник"
        case .wednesday: return "Среда"
        case .thursday: return "Четверг"
        case .friday: return "Пятница"
        case .saturday: return "Суббота"
        case .sunday: return "Воскресенье"
        }
    }

    var shortTitle: String {
        switch self {
        case .monday: return "Пн"
        case .tuesday: return "Вт"
        case .wednesday: return "Ср"
        case .thursday: return "Чт"
        case .friday: return "Пт"
        case .saturday: return "Сб"
        case .sunday: return "Вс"
        }
    }

    static func of(_ date: Date, calendar: Calendar = .current) -> SchoolDay {
        SchoolDay(rawValue: calendar.component(.weekday, from: date)) ?? .monday
    }
}

enum ScheduleTheme: String, CaseIterable, Codable, Identifiable {
    case system, light, dark

    var id: String { rawValue }

    var title: String {
        switch self {
        case .system: return "Как в iOS"
        case .light: return "Светлая"
        case .dark: return "Тёмная"
        }
    }

    var icon: String {
        switch self {
        case .system: return "circle.lefthalf.filled"
        case .light: return "sun.max"
        case .dark: return "moon"
        }
    }
}

struct Lesson: Codable, Equatable, Identifiable {
    var id = UUID()
    var title: String
    var room: String = ""
    var startMinute: Int
    var endMinute: Int

    var isValid: Bool {
        !title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
        && (0..<1440).contains(startMinute)
        && (0..<1440).contains(endMinute)
        && startMinute < endMinute
    }

    var startText: String { Self.timeText(startMinute) }
    var endText: String { Self.timeText(endMinute) }

    static func timeText(_ minutes: Int) -> String {
        String(format: "%02d:%02d", minutes / 60, minutes % 60)
    }
}

struct ScheduleData: Codable, Equatable {
    private(set) var lessonsByDay: [String: [Lesson]] = [:]
    var theme: ScheduleTheme = .system

    var isEmpty: Bool { SchoolDay.allCases.allSatisfy { lessons(on: $0).isEmpty } }

    func lessons(on day: SchoolDay) -> [Lesson] {
        (lessonsByDay[day.key] ?? [])
            .filter { $0.isValid }
            .sorted {
                if $0.startMinute != $1.startMinute { return $0.startMinute < $1.startMinute }
                if $0.endMinute != $1.endMinute { return $0.endMinute < $1.endMinute }
                return $0.id.uuidString < $1.id.uuidString
            }
    }

    mutating func upsert(_ lesson: Lesson, on day: SchoolDay) {
        guard lesson.isValid else { return }
        var values = lessons(on: day).filter { $0.id != lesson.id }
        values.append(lesson)
        lessonsByDay[day.key] = values
    }

    mutating func remove(ids: Set<UUID>, on day: SchoolDay) {
        lessonsByDay[day.key] = lessons(on: day).filter { !ids.contains($0.id) }
    }

    func suggestedStart(on day: SchoolDay) -> Int {
        let next = (lessons(on: day).last?.endMinute ?? 500) + 10
        return next <= 1394 ? next : 510
    }
}
