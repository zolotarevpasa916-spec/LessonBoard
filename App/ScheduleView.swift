import SwiftUI

struct EditorSession: Identifiable {
    let id = UUID()
    let day: SchoolDay
    let lesson: Lesson?
    let suggestedStart: Int
}

@MainActor
struct ScheduleView: View {
    @StateObject private var model = ScheduleViewModel()
    @State private var selectedDay: SchoolDay = .of(Date())
    @State private var editor: EditorSession?

    private let accent = Color(red: 0.30, green: 0.39, blue: 0.90)

    private var preferredScheme: ColorScheme? {
        switch model.data.theme {
        case .system: return nil
        case .light: return .light
        case .dark: return .dark
        }
    }

    var body: some View {
        NavigationStack {
            List {
                Section {
                    weekdaySelector
                        .padding(.vertical, 4)
                }

                Section {
                    let lessons = model.data.lessons(on: selectedDay)

                    if lessons.isEmpty {
                        VStack(alignment: .leading, spacing: 12) {
                            Image(systemName: "calendar.badge.plus")
                                .font(.system(size: 28, weight: .medium))
                                .foregroundStyle(accent)
                            Text("Уроков пока нет")
                                .font(.headline)
                            Button {
                                openEditor()
                            } label: {
                                Label("Добавить урок", systemImage: "plus")
                            }
                            .buttonStyle(.borderless)
                        }
                        .padding(.vertical, 12)
                    } else {
                        ForEach(lessons) { lesson in
                            Button {
                                openEditor(lesson)
                            } label: {
                                lessonRow(lesson)
                            }
                            .buttonStyle(.plain)
                        }
                        .onDelete { offsets in
                            let ids = Set(offsets.map { lessons[$0].id })
                            model.delete(ids: ids, on: selectedDay)
                        }
                    }
                } header: {
                    HStack {
                        Text(selectedDay.title)
                        Spacer()
                        Text("\(model.data.lessons(on: selectedDay).count)")
                            .monospacedDigit()
                    }
                }

                if !model.sharingAvailable {
                    Section {
                        Label("Виджет не подключён к общему хранилищу. Расписание сохраняется локально.", systemImage: "exclamationmark.triangle")
                            .font(.footnote)
                            .foregroundStyle(.secondary)
                    }
                }
            }
            .listStyle(.insetGrouped)
            .navigationTitle("Расписание")
            .toolbar {
                ToolbarItemGroup(placement: .topBarTrailing) {
                    Menu {
                        Picker("Оформление", selection: Binding(
                            get: { model.data.theme },
                            set: { model.setTheme($0) }
                        )) {
                            ForEach(ScheduleTheme.allCases) { mode in
                                Label(mode.title, systemImage: mode.icon)
                                    .tag(mode)
                            }
                        }
                    } label: {
                        Image(systemName: model.data.theme.icon)
                    }
                    .accessibilityLabel("Тема")

                    Button {
                        openEditor()
                    } label: {
                        Image(systemName: "plus")
                    }
                    .accessibilityLabel("Добавить урок")
                }
            }
            .sheet(item: $editor) { session in
                LessonEditor(session: session) { lesson in
                    model.save(lesson, on: session.day)
                }
            }
            .alert("Ошибка", isPresented: Binding(
                get: { model.errorMessage != nil && editor == nil },
                set: { if !$0 { model.errorMessage = nil } }
            )) {
                Button("ОК", role: .cancel) { model.errorMessage = nil }
            } message: {
                Text(model.errorMessage ?? "")
            }
        }
        .tint(accent)
        .preferredColorScheme(preferredScheme)
    }

    private var weekdaySelector: some View {
        HStack(spacing: 4) {
            ForEach(SchoolDay.allCases) { day in
                let selected = day == selectedDay
                Button {
                    withAnimation(.easeInOut(duration: 0.18)) {
                        selectedDay = day
                    }
                } label: {
                    VStack(spacing: 5) {
                        Text(day.shortTitle)
                            .font(.subheadline.weight(.semibold))
                        Circle()
                            .fill(model.data.lessons(on: day).isEmpty ?
                                  Color.clear : (selected ? Color.white : accent))
                            .frame(width: 4, height: 4)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 10)
                    .foregroundStyle(selected ? .white : Color.primary)
                    .background {
                        RoundedRectangle(cornerRadius: 12)
                            .fill(selected ? accent : Color.secondary.opacity(0.10))
                    }
                }
                .buttonStyle(.plain)
                .accessibilityLabel(day.title)
                .accessibilityAddTraits(selected ? .isSelected : [])
            }
        }
    }

    private func lessonRow(_ lesson: Lesson) -> some View {
        HStack(spacing: 12) {
            RoundedRectangle(cornerRadius: 3)
                .fill(accent)
                .frame(width: 4, height: 36)

            VStack(alignment: .leading, spacing: 4) {
                Text(lesson.title)
                    .font(.body.weight(.semibold))
                if !lesson.room.isEmpty {
                    Text("Каб. \(lesson.room)")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }

            Spacer(minLength: 8)

            VStack(alignment: .trailing, spacing: 2) {
                Text(lesson.startText).font(.subheadline.weight(.semibold))
                Text(lesson.endText).font(.caption).foregroundStyle(.secondary)
            }
            .monospacedDigit()

            Image(systemName: "chevron.right")
                .font(.caption2.weight(.semibold))
                .foregroundStyle(.tertiary)
        }
        .padding(.vertical, 5)
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
    }

    private func openEditor(_ lesson: Lesson? = nil) {
        model.errorMessage = nil
        editor = EditorSession(day: selectedDay, lesson: lesson,
                               suggestedStart: model.data.suggestedStart(on: selectedDay))
    }
}
