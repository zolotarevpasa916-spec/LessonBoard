import SwiftUI

struct LessonEditor: View {
    @Environment(\.dismiss) private var dismiss
    let session: EditorSession
    let onSave: (Lesson) -> Bool

    @State private var name: String
    @State private var room: String
    @State private var start: Date
    @State private var end: Date
    @State private var showError = false

    init(session: EditorSession, onSave: @escaping (Lesson) -> Bool) {
        self.session = session
        self.onSave = onSave
        let lesson = session.lesson
        let startMinute = lesson?.startMinute ?? session.suggestedStart
        let endMinute = lesson?.endMinute ?? min(1439, startMinute + 45)
        _name = State(initialValue: lesson?.title ?? "")
        _room = State(initialValue: lesson?.room ?? "")
        _start = State(initialValue: Self.dateForTime(startMinute))
        _end = State(initialValue: Self.dateForTime(endMinute))
    }

    private var draft: Lesson {
        Lesson(id: session.lesson?.id ?? UUID(),
               title: name.trimmingCharacters(in: .whitespacesAndNewlines),
               room: room.trimmingCharacters(in: .whitespacesAndNewlines),
               startMinute: ScheduleLogic.minutes(at: start),
               endMinute: ScheduleLogic.minutes(at: end))
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Предмет") {
                    TextField("Название урока", text: $name)
                        .textInputAutocapitalization(.sentences)
                    TextField("Кабинет (необязательно)", text: $room)
                }

                Section("Время") {
                    DatePicker("Начало", selection: $start, displayedComponents: .hourAndMinute)
                    DatePicker("Конец", selection: $end, displayedComponents: .hourAndMinute)
                    if ScheduleLogic.minutes(at: start) >= ScheduleLogic.minutes(at: end) {
                        Text("Конец должен быть позже начала.")
                            .foregroundStyle(.red)
                            .font(.caption)
                    }
                }

                Section {
                    Text(session.day.title)
                        .foregroundStyle(.secondary)
                }
            }
            .navigationTitle(session.lesson == nil ? "Новый урок" : "Редактирование")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Отмена") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Готово") {
                        if onSave(draft) { dismiss() }
                        else { showError = true }
                    }
                    .disabled(!draft.isValid)
                    .fontWeight(.semibold)
                }
            }
            .alert("Не удалось сохранить", isPresented: $showError) {
                Button("ОК", role: .cancel) {}
            } message: {
                Text("Проверь данные и попробуй ещё раз.")
            }
        }
    }

    private static func dateForTime(_ minute: Int) -> Date {
        let calendar = Calendar.current
        let anchor = calendar.date(from: DateComponents(year: 2025, month: 1, day: 15)) ?? Date()
        return calendar.date(bySettingHour: minute / 60, minute: minute % 60,
                             second: 0, of: anchor) ?? anchor
    }
}
