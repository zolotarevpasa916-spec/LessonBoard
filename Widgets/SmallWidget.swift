import SwiftUI

struct SmallWidget: View {
    let plan: DailyPlan
    let date: Date
    let palette: WidgetPalette

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            WidgetHeader(plan: plan, palette: palette, wide: false)

            ForEach(Array(plan.lessons.prefix(3))) { lesson in
                let running = ScheduleLogic.isRunning(lesson, plan: plan, at: date)
                HStack(spacing: 5) {
                    RoundedRectangle(cornerRadius: 2)
                        .fill(running ? palette.accent : palette.secondary.opacity(0.45))
                        .frame(width: 3, height: 20)

                    Text(lesson.startText)
                        .font(.system(size: 10, weight: .semibold, design: .monospaced))
                        .foregroundStyle(running ? palette.accent : palette.secondary)

                    Text(lesson.title)
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundStyle(running ? palette.accent : palette.text)
                        .lineLimit(1)
                        .minimumScaleFactor(0.7)

                    Spacer(minLength: 0)
                }
                .accessibilityElement(children: .combine)
                .accessibilityAddTraits(running ? .isSelected : [])
            }

            Spacer(minLength: 0)

            if plan.lessons.count > 3 {
                Text("+ \(plan.lessons.count - 3) ещё")
                    .font(.system(size: 10, weight: .medium))
                    .foregroundStyle(palette.secondary)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
    }
}
