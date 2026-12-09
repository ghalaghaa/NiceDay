import SwiftUI
import SwiftData

enum Flag: String, CaseIterable, Codable, Identifiable {
    case home, work, regular, mandatory, hobby

    var id: String { rawValue }

    var title: String { tr(englishTitle) }

    private var englishTitle: String {
        switch self {
        case .home: "Home"
        case .work: "Work"
        case .regular: "Regular"
        case .mandatory: "Mandatory"
        case .hobby: "Hobby"
        }
    }

    var icon: String {
        switch self {
        case .home: "house.fill"
        case .work: "list.bullet.clipboard.fill"
        case .regular: "square"
        case .mandatory: "alarm.fill"
        case .hobby: "gamecontroller.fill"
        }
    }

    /// Icon, dot and label color.
    var color: Color {
        switch self {
        case .home: Color(hex: 0x2F86EB)
        case .work: Color(hex: 0xF2A23A)
        case .regular: Color(hex: 0x8E8E93)
        case .mandatory: Color(hex: 0xE5383B)
        case .hobby: Color(hex: 0x2DBE4E)
        }
    }

    var titleColor: Color { self == .regular ? .adaptive(0x3A3A3A, 0xD0D0D0) : color }
    var iconColor: Color { self == .regular ? .adaptive(0x3A3A3A, 0xD0D0D0) : color }

    /// Progress fill behind a task row.
    var fill: Color {
        switch self {
        case .home: .adaptive(0x93C4F5, 0x1E4A7A)
        case .work: .adaptive(0xF8F3A4, 0x6B5A1E)
        case .regular: .adaptive(0xDCDCDC, 0x3A3A3C)
        case .mandatory: .adaptive(0xF0B8BA, 0x6E2A2D)
        case .hobby: .adaptive(0x93DCA0, 0x1F5A2C)
        }
    }

    /// Soft circle behind the row icon.
    var soft: Color {
        switch self {
        case .home: .adaptive(0xDCEAFB, 0x1B3350)
        case .work: .adaptive(0xFCEBD4, 0x4A3618)
        case .regular: .adaptive(0xEBEBEB, 0x2C2C2E)
        case .mandatory: .adaptive(0xFADADB, 0x4A1E20)
        case .hobby: .adaptive(0xD5F2DB, 0x173D20)
        }
    }
}

@Model
final class TaskItem {
    var id: UUID = UUID()
    var title: String = ""
    var flagRaw: String = Flag.regular.rawValue
    var date: Date = Date()
    var isDone: Bool = false
    var createdAt: Date = Date()
    var isFavorite: Bool = false
    var reminderAt: Date? = nil
    var repeatRaw: String = "none"
    var seriesID: UUID? = nil
    /// Original day, when an unfinished task was moved forward.
    var movedFrom: Date? = nil
    /// Start time as minutes after midnight; -1 when the task has no time.
    var startMinutes: Int = -1
    var durationMinutes: Int = 30
    @Relationship(deleteRule: .cascade, inverse: \TaskStep.task)
    var steps: [TaskStep]? = []

    init(title: String, flag: Flag, date: Date) {
        self.title = title
        self.flagRaw = flag.rawValue
        self.date = date
    }

    var flag: Flag {
        get { Flag(rawValue: flagRaw) ?? .regular }
        set { flagRaw = newValue.rawValue }
    }

    var repeatRule: RepeatRule { RepeatRule(rawValue: repeatRaw) ?? .none }

    var hasTime: Bool { startMinutes >= 0 }
    var endMinutes: Int { min(startMinutes + max(durationMinutes, 5), 24 * 60) }

    /// "9:00 – 9:30 AM" in the app language, or nil.
    var timeText: String? {
        guard hasTime else { return nil }
        return Self.clock(startMinutes) + " – " + Self.clock(endMinutes)
    }

    static func clock(_ minutes: Int) -> String {
        let day = Calendar.app.startOfDay(for: .now)
        let d = Calendar.app.date(byAdding: .minute, value: minutes, to: day)!
        let f = DateFormatter()
        f.locale = L10n.dateLocale
        f.dateFormat = minutes % 60 == 0 ? "h a" : "h:mm a"
        return f.string(from: d)
    }

    var orderedSteps: [TaskStep] {
        (steps ?? []).sorted { $0.order < $1.order }
    }

    var hasSteps: Bool { !(steps ?? []).isEmpty }

    var progress: Double {
        let all = steps ?? []
        if all.isEmpty { return isDone ? 1 : 0 }
        return Double(all.filter(\.isDone).count) / Double(all.count)
    }

    var isComplete: Bool { progress >= 1 }
}

@Model
final class TaskStep {
    var title: String = ""
    var isDone: Bool = false
    var order: Int = 0
    var task: TaskItem?

    init(title: String, isDone: Bool = false, order: Int) {
        self.title = title
        self.isDone = isDone
        self.order = order
    }
}

extension Calendar {
    static var app: Calendar {
        var c = Calendar(identifier: .gregorian)
        c.firstWeekday = 1 // Sunday
        return c
    }
}

#if DEBUG
enum SampleData {
    static func seedIfNeeded(_ context: ModelContext) {
        let count = (try? context.fetchCount(FetchDescriptor<TaskItem>())) ?? 0
        guard count == 0 else { return }
        let cal = Calendar.app
        let today = cal.startOfDay(for: .now)
        let weekStart = cal.dateInterval(of: .weekOfYear, for: today)!.start

        func add(_ title: String, _ flag: Flag, _ day: Date, steps: [(String, Bool)] = []) {
            let t = TaskItem(title: title, flag: flag, date: day)
            context.insert(t)
            for (i, s) in steps.enumerated() {
                let step = TaskStep(title: s.0, isDone: s.1, order: i)
                context.insert(step)
                step.task = t
            }
        }

        add("Family dinner", .home, today)
        add("Design App", .work, today, steps: [("Wireframes", true), ("UI", true), ("Prototype", false)])
        add("Midterm", .mandatory, today, steps: [("Chapter 1", true), ("Chapter 2", false)])
        add("Watch Movie", .hobby, today)

        for (offset, flags) in [(1, [Flag.work, .home]), (2, [.mandatory]), (4, [.hobby]), (6, [.regular])] {
            let day = cal.date(byAdding: .day, value: offset, to: weekStart)!
            guard !cal.isDate(day, inSameDayAs: today) else { continue }
            for f in flags { add(f.title + " task", f, day) }
        }
        try? context.save()
    }
}
#endif
