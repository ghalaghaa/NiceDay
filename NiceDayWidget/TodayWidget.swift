import SwiftUI
import WidgetKit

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
        DayEntry.make(for: date, snap)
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
