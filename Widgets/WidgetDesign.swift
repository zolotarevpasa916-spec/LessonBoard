import SwiftUI

struct WidgetPalette {
    let dark: Bool

    var background: Color {
        dark ? Color(red: 0.095, green: 0.105, blue: 0.135) :
            Color(red: 0.96, green: 0.97, blue: 0.99)
    }

    var text: Color {
        dark ? Color(red: 0.96, green: 0.97, blue: 0.99) :
            Color(red: 0.10, green: 0.12, blue: 0.18)
    }

    var secondary: Color {
        dark ? Color(red: 0.65, green: 0.70, blue: 0.82) :
            Color(red: 0.37, green: 0.42, blue: 0.54)
    }

    var accent: Color {
        dark ? Color(red: 0.59, green: 0.65, blue: 1.0) :
            Color(red: 0.29, green: 0.37, blue: 0.84)
    }

    var tile: Color {
        dark ? Color(red: 0.16, green: 0.18, blue: 0.23) :
            Color(red: 0.89, green: 0.91, blue: 0.97)
    }
}

struct WidgetHeader: View {
    let plan: DailyPlan
    let palette: WidgetPalette
    let wide: Bool

    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: 4) {
            Text(plan.heading)
                .font(.system(size: 16, weight: .bold))
                .lineLimit(1)
                .minimumScaleFactor(0.75)

            Spacer(minLength: 2)

            if wide {
                Text("\(plan.lessons.count) \(lessonWord(plan.lessons.count)) · \(plan.dateText)")
                    .font(.system(size: 10, weight: .medium))
                    .foregroundStyle(palette.secondary)
                    .lineLimit(1)
            } else {
                Text(plan.dateText)
                    .font(.system(size: 10, weight: .medium))
                    .foregroundStyle(palette.secondary)
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
            }
        }
    }

    private func lessonWord(_ count: Int) -> String {
        if (11...14).contains(count % 100) { return "уроков" }
        switch count % 10 {
        case 1: return "урок"
        case 2...4: return "урока"
        default: return "уроков"
        }
    }
}

struct EmptyScheduleWidget: View {
    let palette: WidgetPalette

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Image(systemName: "calendar.badge.plus")
                .font(.system(size: 22, weight: .medium))
                .foregroundStyle(palette.accent)
            Text("Нет уроков")
                .font(.system(size: 16, weight: .bold))
            Text("Добавь расписание в LessonBoard")
                .font(.system(size: 12))
                .foregroundStyle(palette.secondary)
                .lineLimit(3)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
    }
}
