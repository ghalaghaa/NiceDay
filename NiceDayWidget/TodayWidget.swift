import SwiftUI
import WidgetKit

struct DayEntry: TimelineEntry {
    let date: Date
    let tasks: [WidgetTask]
    let arabic: Bool
}

struct Provider: TimelineProvider {
    private var cal: Calendar { var c = Calendar(identifier: .gregorian); c.firstWeekday = 1; return c }

    func placeholder(in context: Context) -> DayEntry {
        DayEntry(date: .now, tasks: [
            WidgetTask(id: UUID(), title: "Family dinner", flagRaw: "home", date: .now, startMinutes: -1, progress: 0),
            WidgetTask(id: UUID(), title: "Design App", flagRaw: "work", date: .now, startMinutes: 600, progress: 0.6),
            WidgetTask(id: UUID(), title: "Watch Movie", flagRaw: "hobby", date: .now, startMinutes: -1, progress: 1),
        ], arabic: false)
    }

    func getSnapshot(in context: Context, completion: @escaping (DayEntry) -> Void) {
        completion(context.isPreview ? placeholder(in: context) : entry(for: .now, WidgetStore.load()))
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<DayEntry>) -> Void) {
        let snap = WidgetStore.load()
        let today = cal.startOfDay(for: .now)
        var entries = [entry(for: .now, snap)]
        for i in 1...3 {
            let midnight = cal.date(byAdding: .day, value: i, to: today)!
            entries.append(entry(for: midnight, snap))
        }
        completion(Timeline(entries: entries, policy: .atEnd))
    }

    private func entry(for date: Date, _ snap: WidgetSnapshot) -> DayEntry {
        let tasks = snap.tasks
            .filter { cal.isDate($0.date, inSameDayAs: date) }
            .sorted { a, b in
                switch (a.startMinutes >= 0, b.startMinutes >= 0) {
                case (true, true): a.startMinutes < b.startMinutes
                case (true, false): true
                case (false, true): false
                default: false
                }
            }
        return DayEntry(date: date, tasks: tasks, arabic: snap.arabic)
    }
}

private func t(_ en: String, _ ar: String, _ arabic: Bool) -> String { arabic ? ar : en }

private func clock(_ minutes: Int, arabic: Bool) -> String {
    let d = Calendar.current.date(byAdding: .minute, value: minutes, to: Calendar.current.startOfDay(for: .now))!
    let f = DateFormatter()
    f.locale = arabic ? Locale(identifier: "ar@numbers=latn") : Locale(identifier: "en_US_POSIX")
    f.dateFormat = minutes % 60 == 0 ? "h a" : "h:mm a"
    return f.string(from: d)
}

struct TodayWidgetView: View {
    @Environment(\.widgetFamily) private var family
    let entry: DayEntry

    private var done: Int { entry.tasks.filter(\.isDone).count }
    private var ink: Color { .adaptive(0x1A1A1A, 0xF2F2F2) }
    private var subtle: Color { .adaptive(0x8E8E93, 0x9A9A9A) }
    private var brown: Color { .adaptive(0x8B7355, 0xB0936E) }

    var body: some View {
        Group {
            switch family {
            case .accessoryRectangular: lockScreen
            case .systemMedium: medium
            default: small
            }
        }
        .environment(\.layoutDirection, entry.arabic ? .rightToLeft : .leftToRight)
        .containerBackground(for: .widget) { Color.adaptive(0xFFFFFF, 0x1C1C1E) }
    }

    private var header: some View {
        let f = DateFormatter()
        f.locale = entry.arabic ? Locale(identifier: "ar@numbers=latn") : Locale(identifier: "en_US_POSIX")
        f.dateFormat = "EEEE d"
        return HStack {
            Text(f.string(from: entry.date))
                .font(.system(size: 12, weight: .semibold))
                .foregroundStyle(brown)
                .lineLimit(1)
            Spacer(minLength: 4)
            ProgressRing(done: done, total: entry.tasks.count, tint: brown)
        }
    }

    private var small: some View {
        VStack(alignment: .leading, spacing: 6) {
            header
            if entry.tasks.isEmpty {
                Spacer()
                Text(t("No tasks today", "لا توجد مهام اليوم", entry.arabic))
                    .font(.system(size: 12)).foregroundStyle(subtle)
                Spacer()
            } else {
                ForEach(entry.tasks.prefix(4)) { task in row(task, showTime: false) }
                Spacer(minLength: 0)
            }
        }
    }

    private var medium: some View {
        HStack(alignment: .top, spacing: 14) {
            VStack(alignment: .leading, spacing: 4) {
                let f: DateFormatter = {
                    let f = DateFormatter()
                    f.locale = entry.arabic ? Locale(identifier: "ar@numbers=latn") : Locale(identifier: "en_US_POSIX")
                    f.dateFormat = "EEEE"
                    return f
                }()
                Text(f.string(from: entry.date))
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundStyle(brown)
                Text("\(Calendar.current.component(.day, from: entry.date))")
                    .font(.system(size: 38, weight: .bold))
                    .foregroundStyle(ink)
                Spacer(minLength: 0)
                ProgressRing(done: done, total: entry.tasks.count, tint: brown, size: 30)
                Text("\(done)/\(entry.tasks.count) " + t("done", "منجزة", entry.arabic))
                    .font(.system(size: 11)).foregroundStyle(subtle)
            }
            .frame(width: 86, alignment: .leading)

            VStack(alignment: .leading, spacing: 7) {
                if entry.tasks.isEmpty {
                    Spacer()
                    Text(t("No tasks today — enjoy your day!", "لا توجد مهام اليوم — استمتع بيومك!", entry.arabic))
                        .font(.system(size: 12)).foregroundStyle(subtle)
                    Spacer()
                } else {
                    ForEach(entry.tasks.prefix(5)) { task in row(task, showTime: true) }
                    if entry.tasks.count > 5 {
                        Text("+\(entry.tasks.count - 5)")
                            .font(.system(size: 11)).foregroundStyle(subtle)
                    }
                    Spacer(minLength: 0)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }

    private var lockScreen: some View {
        let left = entry.tasks.count - done
        return VStack(alignment: .leading, spacing: 2) {
            Text(left == 0
                 ? t("All done ✓", "خلصت كل شي ✓", entry.arabic)
                 : (entry.arabic ? "باقي \(left) مهام" : "\(left) tasks left"))
                .font(.system(size: 14, weight: .semibold))
            if let next = entry.tasks.first(where: { !$0.isDone }) {
                Text(next.title).font(.system(size: 12)).lineLimit(1)
            }
        }
    }

    private func row(_ task: WidgetTask, showTime: Bool) -> some View {
        HStack(spacing: 6) {
            Image(systemName: task.isDone ? "checkmark.circle.fill" : "circle")
                .font(.system(size: 11))
                .foregroundStyle(task.color)
            Text(task.title)
                .font(.system(size: 12, weight: .medium))
                .foregroundStyle(task.isDone ? subtle : ink)
                .strikethrough(task.isDone)
                .lineLimit(1)
            Spacer(minLength: 2)
            if showTime, task.startMinutes >= 0 {
                Text(clock(task.startMinutes, arabic: entry.arabic))
                    .font(.system(size: 10))
                    .foregroundStyle(subtle)
            }
        }
    }
}

struct ProgressRing: View {
    let done: Int
    let total: Int
    let tint: Color
    var size: CGFloat = 18

    var body: some View {
        ZStack {
            Circle().stroke(tint.opacity(0.2), lineWidth: 3)
            Circle()
                .trim(from: 0, to: total == 0 ? 0 : CGFloat(done) / CGFloat(total))
                .stroke(tint, style: StrokeStyle(lineWidth: 3, lineCap: .round))
                .rotationEffect(.degrees(-90))
        }
        .frame(width: size, height: size)
    }
}

struct TodayTasksWidget: Widget {
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: WidgetStore.kind, provider: Provider()) { entry in
            TodayWidgetView(entry: entry)
        }
        .configurationDisplayName("مهام اليوم – Today")
        .description("Today's tasks at a glance. مهام يومك بنظرة.")
        .supportedFamilies([.systemSmall, .systemMedium, .accessoryRectangular])
    }
}

@main
struct NiceDayWidgets: WidgetBundle {
    var body: some Widget { TodayTasksWidget() }
}
