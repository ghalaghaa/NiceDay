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

    var titleColor: Color { self == .regular ? Color(hex: 0x3A3A3A) : color }
    var iconColor: Color { self == .regular ? Color(hex: 0x3A3A3A) : color }

    /// Progress fill behind a task row.
    var fill: Color {
        switch self {
        case .home: Color(hex: 0x93C4F5)
        case .work: Color(hex: 0xF8F3A4)
        case .regular: Color(hex: 0xDCDCDC)
        case .mandatory: Color(hex: 0xF0B8BA)
        case .hobby: Color(hex: 0x93DCA0)
        }
    }

    /// Soft circle behind the row icon.
    var soft: Color {
        switch self {
        case .home: Color(hex: 0xDCEAFB)
        case .work: Color(hex: 0xFCEBD4)
        case .regular: Color(hex: 0xEBEBEB)
        case .mandatory: Color(hex: 0xFADADB)
        case .hobby: Color(hex: 0xD5F2DB)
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
