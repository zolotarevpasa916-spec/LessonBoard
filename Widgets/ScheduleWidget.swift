import SwiftUI
import WidgetKit

struct ScheduleEntry: TimelineEntry {
    let date: Date
    let schedule: ScheduleData

    var plan: DailyPlan? { ScheduleLogic.plan(at: date, schedule: schedule) }
}

struct ScheduleProvider: TimelineProvider {
    func placeholder(in context: Context) -> ScheduleEntry {
        previewEntry()
    }

    func getSnapshot(in context: Context, completion: @escaping (ScheduleEntry) -> Void) {
        completion(context.isPreview ? previewEntry() : liveEntry())
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<ScheduleEntry>) -> Void) {
        let now = Date()
        let schedule = (try? ScheduleStore.load()) ?? ScheduleData()
        let entries = ScheduleLogic.entryDates(after: now, schedule: schedule).map {
            ScheduleEntry(date: $0, schedule: schedule)
        }
        completion(Timeline(entries: entries, policy: .atEnd))
    }

    private func liveEntry() -> ScheduleEntry {
        ScheduleEntry(date: Date(), schedule: (try? ScheduleStore.load()) ?? ScheduleData())
    }

    private func previewEntry() -> ScheduleEntry {
        let calendar = Calendar.current
        let date = calendar.date(bySettingHour: 7, minute: 0, second: 0, of: Date()) ?? Date()
        var sample = ScheduleData()
        let day = SchoolDay.of(date)
        [
            Lesson(title: "Математика", room: "205", startMinute: 510, endMinute: 555),
            Lesson(title: "Физика", room: "108", startMinute: 565, endMinute: 610),
            Lesson(title: "История", room: "307", startMinute: 620, endMinute: 665),
            Lesson(title: "Информатика", room: "212", startMinute: 675, endMinute: 720)
        ].forEach { sample.upsert($0, on: day) }
        return ScheduleEntry(date: date, schedule: sample)
    }
}

struct ScheduleWidgetView: View {
    @Environment(\.widgetFamily) private var family
    @Environment(\.colorScheme) private var colorScheme
    let entry: ScheduleEntry

    private var palette: WidgetPalette {
        let dark: Bool
        switch entry.schedule.theme {
        case .system: dark = colorScheme == .dark
        case .light: dark = false
        case .dark: dark = true
        }
        return WidgetPalette(dark: dark)
    }

    var body: some View {
        Group {
            if let plan = entry.plan {
                if family == .systemMedium {
                    MediumWidget(plan: plan, date: entry.date, palette: palette)
                } else {
                    SmallWidget(plan: plan, date: entry.date, palette: palette)
                }
            } else {
                EmptyScheduleWidget(palette: palette)
            }
        }
        .foregroundStyle(palette.text)
        .containerBackground(for: .widget) {
            palette.background
        }
    }
}

@main
struct LessonBoardWidget: Widget {
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: "LessonBoard.Schedule", provider: ScheduleProvider()) { entry in
            ScheduleWidgetView(entry: entry)
        }
        .configurationDisplayName("LessonBoard")
        .description("Ближайшие уроки из твоего расписания.")
        .supportedFamilies([.systemSmall, .systemMedium])
    }
}
