import SwiftUI
import SwiftData

enum EditorMode: Identifiable {
    case add
    case edit(TaskItem)

    var id: String {
        switch self {
        case .add: "add"
        case .edit(let t): t.id.uuidString
        }
    }
}

struct TaskEditorSheet: View {
    let mode: EditorMode
    let onClose: () -> Void

    @Environment(\.modelContext) private var context

    @State private var title: String
    @State private var flag: Flag?
    @State private var steps: [DraftStep]
    @State private var date: Date
    @State private var isFavorite: Bool
    @State private var reminderOn: Bool
    @State private var reminderTime: Date
    @State private var repeatRule: RepeatRule
    @State private var hasTime: Bool
    @State private var startTime: Date
    @State private var duration: Int
    @State private var showFlags = false
    @State private var showDatePicker = false
    @FocusState private var focused: Bool

    struct DraftStep: Identifiable {
        let id = UUID()
        var title = ""
        var isDone = false
        var existing: TaskStep?
    }

    init(mode: EditorMode, defaultDate: Date, onClose: @escaping () -> Void) {
        self.mode = mode
        self.onClose = onClose
        switch mode {
        case .add:
            _title = State(initialValue: "")
            _flag = State(initialValue: nil)
            _steps = State(initialValue: [DraftStep(), DraftStep()])
            _date = State(initialValue: defaultDate)
            _isFavorite = State(initialValue: false)
            _reminderOn = State(initialValue: false)
            _reminderTime = State(initialValue: Self.defaultReminderTime())
            _repeatRule = State(initialValue: .none)
            _hasTime = State(initialValue: false)
            _startTime = State(initialValue: Self.defaultReminderTime())
            _duration = State(initialValue: 30)
        case .edit(let task):
            _title = State(initialValue: task.title)
            _flag = State(initialValue: task.flag)
            var drafts = task.orderedSteps.map { DraftStep(title: $0.title, isDone: $0.isDone, existing: $0) }
            while drafts.count < 2 { drafts.append(DraftStep()) }
            _steps = State(initialValue: drafts)
            _date = State(initialValue: task.date)
            _isFavorite = State(initialValue: task.isFavorite)
            _reminderOn = State(initialValue: task.reminderAt != nil)
            _reminderTime = State(initialValue: task.reminderAt ?? Self.defaultReminderTime())
            _repeatRule = State(initialValue: task.repeatRule)
            _hasTime = State(initialValue: task.hasTime)
            _startTime = State(initialValue: task.hasTime
                ? Calendar.app.date(byAdding: .minute, value: task.startMinutes, to: Calendar.app.startOfDay(for: .now))!
                : Self.defaultReminderTime())
            _duration = State(initialValue: task.durationMinutes)
        }
    }

    /// About 15–30 minutes from now, rounded to a quarter hour (never past midnight).
    private static func defaultReminderTime() -> Date {
        let cal = Calendar.current
        let now = Date()
        let minute = cal.component(.minute, from: now)
        let add = (15 - minute % 15) + 15
        let rounded = cal.date(byAdding: .minute, value: add, to: now)!
        let clean = cal.date(bySetting: .second, value: 0, of: rounded) ?? rounded
        if cal.isDate(clean, inSameDayAs: now) { return clean }
        return cal.date(bySettingHour: 23, minute: 59, second: 0, of: now) ?? now
    }

    /// The task's day combined with the chosen reminder time.
    private var reminderDate: Date {
        let cal = Calendar.current
        let t = cal.dateComponents([.hour, .minute], from: reminderTime)
        return cal.date(bySettingHour: t.hour ?? 9, minute: t.minute ?? 0, second: 0, of: date) ?? date
    }

    private var isEdit: Bool { if case .edit = mode { true } else { false } }
    private var canSave: Bool { !title.trimmingCharacters(in: .whitespaces).isEmpty }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                HStack {
                    Text(tr(isEdit ? "Edit" : "Add"))
                        .font(.system(size: 17, weight: .semibold))
                    Spacer()
                    Button {
                        withAnimation(.snappy) { isFavorite.toggle() }
                    } label: {
                        Image(systemName: isFavorite ? "star.fill" : "star")
                            .font(.system(size: 20))
                            .foregroundStyle(isFavorite ? Theme.star : Theme.ink.opacity(0.45))
                            .frame(width: 34, height: 34)
                            .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .padding(.trailing, 6)
                    CloseButton(size: 28) { onClose() }
                }
                .padding(.top, 4)

                nameField
                    .padding(.top, 40)
                    .zIndex(1)

                HStack {
                    Text(tr("Steps"))
                        .font(.system(size: 15, weight: .medium))
                    Spacer()
                    Button {
                        withAnimation(.snappy) { steps.append(DraftStep()) }
                    } label: {
                        Image(systemName: "plus.circle")
                            .font(.system(size: 20, weight: .light))
                            .foregroundStyle(Theme.ink.opacity(0.6))
                    }
                    .buttonStyle(.plain)
                }
                .padding(.top, 26)

                VStack(spacing: 7) {
                    ForEach($steps) { $step in
                        HStack(spacing: 12) {
                            Button { step.isDone.toggle() } label: {
                                Image(systemName: step.isDone ? "checkmark.circle" : "circle")
                                    .font(.system(size: 22, weight: .light))
                                    .foregroundStyle(Theme.ink.opacity(0.6))
                            }
                            .padding(.leading, 4)
                            .buttonStyle(.plain)
                            SmartTextField("", text: $step.title)
                                .font(.system(size: 14))
                                .focused($focused)
                                .padding(.horizontal, 12)
                                .frame(height: 42)
                                .background(Theme.field)
                                .clipShape(RoundedRectangle(cornerRadius: 11, style: .continuous))
                        }
                        .transition(.opacity.combined(with: .move(edge: .top)))
                    }
                }
                .padding(.top, 10)

                Text(tr("Date"))
                    .font(.system(size: 15, weight: .medium))
                    .padding(.top, 48)

                Button { showDatePicker = true } label: {
                    HStack {
                        Text(Self.dateText(date))
                            .font(.system(size: 14))
                            .foregroundStyle(Theme.ink.opacity(0.85))
                        Spacer()
                        Image(systemName: "calendar")
                            .font(.system(size: 19, weight: .light))
                            .foregroundStyle(Theme.ink.opacity(0.55))
                    }
                    .padding(.horizontal, 12)
                    .frame(height: 42)
                    .background(Theme.field)
                    .clipShape(RoundedRectangle(cornerRadius: 11, style: .continuous))
                }
                .buttonStyle(.plain)
                .padding(.top, 12)

                timeSection
                    .padding(.top, 28)

                repeatSection
                    .padding(.top, 28)

                reminderSection
                    .padding(.top, 28)

                HStack {
                    Spacer()
                    Button(action: save) {
                        Text(tr("Done"))
                            .font(.system(size: 19))
                            .foregroundStyle(Theme.ink.opacity(0.85))
                            .frame(width: 229, height: 45)
                            .background(Theme.beige)
                            .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                    }
                    .buttonStyle(.plain)
                    .opacity(canSave ? 1 : 0.6)
                    Spacer()
                }
                .padding(.top, 40)
                .padding(.bottom, 40)
            }
            .padding(.horizontal, 22)
        }
        .scrollIndicators(.hidden)
        .scrollDismissesKeyboard(.interactively)
        .background(Theme.bg)
        .sheet(isPresented: $showDatePicker) {
            CalendarSheet(date: $date)
        }
    }

    private var nameField: some View {
        HStack {
            SmartTextField(tr("Task name"), text: $title)
                .font(.system(size: 14))
                .focused($focused)
            Button {
                focused = false
                withAnimation(.snappy(duration: 0.25)) { showFlags.toggle() }
            } label: {
                Circle()
                    .fill(flag?.color ?? Theme.brown)
                    .frame(width: 11, height: 11)
                    .padding(12)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
        }
        .padding(.leading, 12)
        .frame(height: 50)
        .background(Theme.field)
        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
        .overlay(alignment: .topTrailing) {
            if showFlags {
                FlagCard(
                    onSelect: { f in
                        withAnimation(.snappy(duration: 0.25)) {
                            flag = f
                            showFlags = false
                        }
                    },
                    onClose: { withAnimation(.snappy(duration: 0.25)) { showFlags = false } }
                )
                .offset(x: 10, y: 40)
                .transition(.scale(scale: 0.9, anchor: .topTrailing).combined(with: .opacity))
            }
        }
    }

    private static let durations = [15, 30, 45, 60, 90, 120, 180, 240]

    static func durationText(_ m: Int) -> String {
        let h = m / 60, r = m % 60
        if L10n.isArabic {
            if h == 0 { return "\(r) دقيقة" }
            return r == 0 ? (h == 1 ? "ساعة" : h == 2 ? "ساعتين" : "\(h) ساعات") : "\(h):\(String(format: "%02d", r)) ساعة"
        }
        if h == 0 { return "\(r) min" }
        return r == 0 ? "\(h) hr" : "\(h).\(r * 10 / 60) hr"
    }

    private var timeSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text(tr("Time"))
                    .font(.system(size: 15, weight: .medium))
                Spacer()
                Toggle("", isOn: $hasTime.animation(.snappy))
                    .labelsHidden()
                    .tint(Theme.brown)
            }
            if hasTime {
                HStack(spacing: 8) {
                    Image(systemName: "clock")
                        .font(.system(size: 16, weight: .light))
                        .foregroundStyle(Theme.ink.opacity(0.55))
                    DatePicker("", selection: $startTime, displayedComponents: .hourAndMinute)
                        .labelsHidden()
                        .tint(Theme.brown)
                    Spacer()
                    Menu {
                        Picker("", selection: $duration) {
                            ForEach(Self.durations, id: \.self) { m in
                                Text(Self.durationText(m)).tag(m)
                            }
                        }
                    } label: {
                        HStack(spacing: 4) {
                            Image(systemName: "hourglass")
                                .font(.system(size: 12))
                            Text(Self.durationText(duration))
                                .font(.system(size: 13))
                        }
                        .foregroundStyle(Theme.ink.opacity(0.8))
                        .padding(.horizontal, 10)
                        .frame(height: 32)
                        .background(Capsule().fill(Theme.bg))
                    }
                    .buttonStyle(.plain)
                }
                .padding(.horizontal, 12)
                .frame(height: 46)
                .background(Theme.field)
                .clipShape(RoundedRectangle(cornerRadius: 11, style: .continuous))
                .transition(.opacity.combined(with: .move(edge: .top)))
            }
        }
    }

    private var repeatSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(tr("Repeat"))
                .font(.system(size: 15, weight: .medium))
            Menu {
                Picker("", selection: $repeatRule) {
                    ForEach(RepeatRule.allCases) { rule in
                        Text(rule.title).tag(rule)
                    }
                }
            } label: {
                HStack {
                    Image(systemName: "arrow.triangle.2.circlepath")
                        .font(.system(size: 15, weight: .light))
                        .foregroundStyle(Theme.ink.opacity(0.55))
                    Text(repeatRule.title)
                        .font(.system(size: 14))
                        .foregroundStyle(Theme.ink.opacity(0.85))
                    Spacer()
                    Image(systemName: "chevron.up.chevron.down")
                        .font(.system(size: 12))
                        .foregroundStyle(Theme.ink.opacity(0.45))
                }
                .padding(.horizontal, 12)
                .frame(height: 42)
                .background(Theme.field)
                .clipShape(RoundedRectangle(cornerRadius: 11, style: .continuous))
            }
            .buttonStyle(.plain)
        }
    }

    private var reminderSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text(tr("Reminder"))
                    .font(.system(size: 15, weight: .medium))
                Spacer()
                Toggle("", isOn: $reminderOn.animation(.snappy))
                    .labelsHidden()
                    .tint(Theme.brown)
            }
            if reminderOn {
                HStack(spacing: 8) {
                    Image(systemName: "bell")
                        .font(.system(size: 16, weight: .light))
                        .foregroundStyle(Theme.ink.opacity(0.55))
                    TimelineView(.periodic(from: .now, by: 1)) { ctx in
                        Text(Reminders.countdownText(to: reminderDate, from: ctx.date).map { L10n.isArabic ? "بعد \($0)" : "in \($0)" } ?? tr("Time has passed"))
                            .font(.system(size: 13).monospacedDigit())
                            .foregroundStyle(Theme.subtle)
                    }
                    Spacer()
                    DatePicker("", selection: $reminderTime, displayedComponents: .hourAndMinute)
                        .labelsHidden()
                        .tint(Theme.brown)
                }
                .padding(.leading, 12)
                .padding(.trailing, 4)
                .frame(height: 46)
                .background(Theme.field)
                .clipShape(RoundedRectangle(cornerRadius: 11, style: .continuous))
                .transition(.opacity.combined(with: .move(edge: .top)))
            }
        }
        .onChange(of: reminderOn) { _, on in
            if on { Task { await Reminders.requestPermission() } }
        }
    }

    static func dateText(_ date: Date) -> String {
        let f = DateFormatter()
        f.locale = L10n.dateLocale
        f.dateFormat = L10n.isArabic ? "d MMMM yyyy" : "d MMM, yyyy"
        return f.string(from: date).lowercased()
    }

    private func save() {
        let name = title.trimmingCharacters(in: .whitespaces)
        guard !name.isEmpty else { return }
        let cleanSteps = steps.filter { !$0.title.trimmingCharacters(in: .whitespaces).isEmpty }
        let day = Calendar.app.startOfDay(for: date)

        let task: TaskItem
        switch mode {
        case .add:
            task = TaskItem(title: name, flag: flag ?? .regular, date: day)
            context.insert(task)
        case .edit(let existing):
            task = existing
            task.title = name
            task.flag = flag ?? .regular
            task.date = day
            let kept = Set(cleanSteps.compactMap { $0.existing?.persistentModelID })
            for old in task.steps ?? [] where !kept.contains(old.persistentModelID) {
                context.delete(old)
            }
        }

        for (index, draft) in cleanSteps.enumerated() {
            let title = draft.title.trimmingCharacters(in: .whitespaces)
            if let step = draft.existing {
                step.title = title
                step.isDone = draft.isDone
                step.order = index
            } else {
                let step = TaskStep(title: title, isDone: draft.isDone, order: index)
                context.insert(step)
                step.task = task
            }
        }
        task.isFavorite = isFavorite
        task.reminderAt = reminderOn ? reminderDate : nil
        if hasTime {
            let hm = Calendar.app.dateComponents([.hour, .minute], from: startTime)
            task.startMinutes = (hm.hour ?? 0) * 60 + (hm.minute ?? 0)
            task.durationMinutes = duration
        } else {
            task.startMinutes = -1
        }
        try? context.save()
        Reminders.schedule(for: task)
        // Repeating: later days follow this task's latest details.
        if task.seriesID != nil || repeatRule != .none {
            Planner.restartSeries(from: task, rule: repeatRule, context: context)
            Planner.generate(context, showing: day)
        }
        onClose()
    }
}

struct CalendarSheet: View {
    @Binding var date: Date
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        VStack(spacing: 0) {
            HStack {
                Spacer()
                CloseButton { dismiss() }
            }
            .padding([.top, .horizontal], 20)
            DatePicker("", selection: $date, displayedComponents: .date)
                .datePickerStyle(.graphical)
                .labelsHidden()
                .tint(Theme.brown)
                .padding(.horizontal, 16)
                .onChange(of: date) { dismiss() }
            Spacer(minLength: 0)
        }
        .presentationDetents([.medium])
        .environment(\.layoutDirection, L10n.isArabic ? .rightToLeft : .leftToRight)
        .environment(\.locale, L10n.isArabic ? Locale(identifier: "ar@numbers=latn") : Locale(identifier: "en"))
        .presentationDragIndicator(.visible)
    }
}
