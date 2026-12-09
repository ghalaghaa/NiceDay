import Foundation
import SwiftData

enum RepeatRule: String, CaseIterable, Identifiable {
    case none, daily, weekdays, weekly, monthly

    var id: String { rawValue }

    var title: String {
        switch self {
        case .none: tr("Never")
        case .daily: tr("Daily")
        case .weekdays: tr("Weekdays (Sun–Thu)")
        case .weekly: tr("Weekly")
        case .monthly: tr("Monthly")
        }
    }

    /// Does a series that started on `anchor` fall on `day`?
    func matches(_ day: Date, anchor: Date, cal: Calendar = .app) -> Bool {
        switch self {
        case .none: false
        case .daily: true
        case .weekdays: (1...5).contains(cal.component(.weekday, from: day)) // Sun–Thu
        case .weekly: cal.component(.weekday, from: day) == cal.component(.weekday, from: anchor)
        case .monthly: cal.component(.day, from: day) == cal.component(.day, from: anchor)
        }
    }
}

/// Creates the days of repeating tasks and moves unfinished tasks forward.
enum Planner {
    static let carryOverKey = "carryOver"
    private static let throughKey = "seriesGeneratedThrough"

    static var carryOverEnabled: Bool {
        UserDefaults.standard.object(forKey: carryOverKey) as? Bool ?? true
    }

    private static var generatedThrough: [String: Double] {
        get { UserDefaults.standard.dictionary(forKey: throughKey) as? [String: Double] ?? [:] }
        set { UserDefaults.standard.set(newValue, forKey: throughKey) }
    }

    /// Make sure every repeating task has its copies up to `end` (at most 60 days ahead).
    static func generate(_ context: ModelContext, showing selected: Date) {
        let cal = Calendar.app
        let today = cal.startOfDay(for: .now)
        let weekEnd = cal.dateInterval(of: .weekOfYear, for: selected)!.end
        let end = min(max(cal.date(byAdding: .day, value: 7, to: today)!, weekEnd),
                      cal.date(byAdding: .day, value: 60, to: today)!)

        let all = (try? context.fetch(FetchDescriptor<TaskItem>())) ?? []
        let series = Dictionary(grouping: all.filter { $0.seriesID != nil }, by: { $0.seriesID! })
        var through = generatedThrough
        var changed = false

        for (id, items) in series {
            guard let template = items.max(by: { $0.date < $1.date }),
                  template.repeatRule != .none,
                  let anchor = items.map(\.date).min() else { continue }

            let key = id.uuidString
            let last = max(template.date, Date(timeIntervalSince1970: through[key] ?? 0))
            var day = max(cal.date(byAdding: .day, value: 1, to: cal.startOfDay(for: last))!, today)

            while day < end {
                if template.repeatRule.matches(day, anchor: anchor) {
                    copy(template, to: day, context: context)
                    changed = true
                }
                day = cal.date(byAdding: .day, value: 1, to: day)!
            }
            if (through[key] ?? 0) < end.timeIntervalSince1970 {
                through[key] = end.timeIntervalSince1970
            }
        }
        generatedThrough = through
        if changed { try? context.save() }
    }

    private static func copy(_ template: TaskItem, to day: Date, context: ModelContext) {
        let t = TaskItem(title: template.title, flag: template.flag, date: day)
        t.isFavorite = template.isFavorite
        t.repeatRaw = template.repeatRaw
        t.startMinutes = template.startMinutes
        t.durationMinutes = template.durationMinutes
        t.seriesID = template.seriesID
        context.insert(t)
        for s in template.orderedSteps {
            let step = TaskStep(title: s.title, order: s.order)
            context.insert(step)
            step.task = t
        }
        if let r = template.reminderAt {
            let cal = Calendar.current
            let hm = cal.dateComponents([.hour, .minute], from: r)
            t.reminderAt = cal.date(bySettingHour: hm.hour ?? 9, minute: hm.minute ?? 0, second: 0, of: day)
            Reminders.schedule(for: t)
        }
    }

    /// After a repeating task is edited: end its old series from that day on, and start
    /// a new one (if it still repeats) that follows the edited task.
    static func restartSeries(from task: TaskItem, rule: RepeatRule, context: ModelContext) {
        if let old = task.seriesID {
            let all = (try? context.fetch(FetchDescriptor<TaskItem>())) ?? []
            for other in all where other.seriesID == old && other.id != task.id {
                if other.date > task.date && !other.isComplete {
                    Reminders.cancel(id: other.id)
                    context.delete(other)
                } else {
                    other.repeatRaw = RepeatRule.none.rawValue
                    other.seriesID = nil
                }
            }
            generatedThrough[old.uuidString] = nil
        }
        task.repeatRaw = rule.rawValue
        task.seriesID = rule == .none ? nil : UUID()
        try? context.save()
    }

    /// Move unfinished one-off tasks from earlier days to today.
    static func carryOver(_ context: ModelContext) {
        guard carryOverEnabled else { return }
        let today = Calendar.app.startOfDay(for: .now)
        let all = (try? context.fetch(FetchDescriptor<TaskItem>())) ?? []
        var changed = false
        for t in all where t.date < today && t.seriesID == nil && !t.isComplete {
            if t.movedFrom == nil { t.movedFrom = t.date }
            t.date = today
            if let r = t.reminderAt, r < .now { t.reminderAt = nil }
            changed = true
        }
        if changed { try? context.save() }
    }
}
