import SwiftUI

struct MediumWidget: View {
    let plan: DailyPlan
    let date: Date
    let palette: WidgetPalette

    private let columns = [GridItem(.flexible(), spacing: 6), GridItem(.flexible(), spacing: 6)]

    var body: some View {
        VStack(alignment: .leading, spacing: 7) {
            WidgetHeader(plan: plan, palette: palette, wide: true)

            LazyVGrid(columns: columns, alignment: .leading, spacing: 6) {
                ForEach(Array(plan.lessons.prefix(4))) { lesson in
                    tile(lesson)
                }
            }

            Spacer(minLength: 0)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
    }

    private func tile(_ lesson: Lesson) -> some View {
        let running = ScheduleLogic.isRunning(lesson, plan: plan, at: date)
        return VStack(alignment: .leading, spacing: 3) {
            HStack(spacing: 3) {
                Text("\(lesson.startText)–\(lesson.endText)")
                    .font(.system(size: 9, weight: .semibold, design: .monospaced))
                    .foregroundStyle(running ? palette.accent : palette.secondary)
                    .lineLimit(1)
                Spacer(minLength: 0)
                if running {
                    Circle()
                        .fill(palette.accent)
                        .frame(width: 5, height: 5)
                        .accessibilityLabel("Идёт сейчас")
                }
            }

            HStack(spacing: 4) {
                Text(lesson.title)
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundStyle(running ? palette.accent : palette.text)
                    .lineLimit(1)
                    .minimumScaleFactor(0.75)

                Spacer(minLength: 0)

                if !lesson.room.isEmpty {
                    Text(lesson.room)
                        .font(.system(size: 9, weight: .medium))
                        .foregroundStyle(palette.secondary)
                        .lineLimit(1)
                        .accessibilityLabel("Кабинет \(lesson.room)")
                }
            }
        }
        .padding(.horizontal, 7)
        .padding(.vertical, 6)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background {
            RoundedRectangle(cornerRadius: 9)
                .fill(palette.tile)
        }
        .accessibilityElement(children: .combine)
    }
}
