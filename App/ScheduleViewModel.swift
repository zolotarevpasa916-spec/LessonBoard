import SwiftUI
import WidgetKit

@MainActor
final class ScheduleViewModel: ObservableObject {
    @Published private(set) var data = ScheduleData()
    @Published var errorMessage: String?

    init() {
        do {
            data = try ScheduleStore.load()
            // If previously saved locally, make the schedule visible to the widget.
            if ScheduleStore.sharingAvailable {
                try ScheduleStore.save(data)
                WidgetCenter.shared.reloadAllTimelines()
            }
        } catch {
            errorMessage = "Не удалось загрузить расписание. \(error.localizedDescription)"
        }
    }

    var sharingAvailable: Bool { ScheduleStore.sharingAvailable }

    @discardableResult
    func save(_ lesson: Lesson, on day: SchoolDay) -> Bool {
        guard lesson.isValid else { return false }
        return update { $0.upsert(lesson, on: day) }
    }

    func delete(ids: Set<UUID>, on day: SchoolDay) {
        _ = update { $0.remove(ids: ids, on: day) }
    }

    func setTheme(_ theme: ScheduleTheme) {
        _ = update { $0.theme = theme }
    }

    @discardableResult
    private func update(_ change: (inout ScheduleData) -> Void) -> Bool {
        var next = data
        change(&next)
        do {
            try ScheduleStore.save(next)
            data = next
            WidgetCenter.shared.reloadAllTimelines()
            return true
        } catch {
            errorMessage = "Не удалось сохранить изменения. \(error.localizedDescription)"
            return false
        }
    }
}
