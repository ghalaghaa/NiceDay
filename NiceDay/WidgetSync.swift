import Foundation

/// Sends yesterday-to-next-week's tasks to the home-screen widget.
enum WidgetSync {
    static func publish(_ tasks: [TaskItem]) {
        let cal = Calendar.app
        let today = cal.startOfDay(for: .now)
        let from = cal.date(byAdding: .day, value: -1, to: today)!
        let to = cal.date(byAdding: .day, value: 8, to: today)!
        let items = tasks
            .filter { $0.date >= from && $0.date < to }
            .map { WidgetTask(id: $0.id, title: $0.title, flagRaw: $0.flagRaw, date: $0.date,
                              startMinutes: $0.startMinutes, progress: $0.progress) }
        WidgetStore.save(WidgetSnapshot(
            tasks: items,
            arabic: L10n.isArabic,
            name: UserDefaults.standard.string(forKey: L10n.nameKey) ?? ""
        ))
    }
}
