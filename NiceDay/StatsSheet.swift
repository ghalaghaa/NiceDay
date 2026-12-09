import SwiftUI
import SwiftData
import Charts

struct StatsSheet: View {
    @Query private var tasks: [TaskItem]
    @Environment(\.dismiss) private var dismiss

    private let cal = Calendar.app
    private var today: Date { cal.startOfDay(for: .now) }
    private var weekDays: [Date] {
        let start = cal.dateInterval(of: .weekOfYear, for: today)!.start
        return (0..<7).map { cal.date(byAdding: .day, value: $0, to: start)! }
    }

    private var weekTasks: [TaskItem] {
        let start = weekDays[0], end = cal.date(byAdding: .day, value: 7, to: start)!
        return tasks.filter { $0.date >= start && $0.date < end }
    }

    /// Days on which at least one task was finished.
    private var activeDays: Set<Date> {
        Set(tasks.filter(\.isComplete).map { cal.startOfDay(for: $0.date) })
    }

    private var currentStreak: Int {
        var day = activeDays.contains(today) ? today : cal.date(byAdding: .day, value: -1, to: today)!
        var count = 0
        while activeDays.contains(day) {
            count += 1
            day = cal.date(byAdding: .day, value: -1, to: day)!
        }
        return count
    }

    private var bestStreak: Int {
        var best = 0, run = 0
        var previous: Date?
        for day in activeDays.sorted() {
            if let p = previous, cal.date(byAdding: .day, value: 1, to: p) == day { run += 1 } else { run = 1 }
            best = max(best, run)
            previous = day
        }
        return best
    }

    private let dayLabels = ["SUN", "MON", "TUE", "WED", "THUR", "FRI", "SAT"]

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                HStack {
                    Text(tr("Your progress"))
                        .font(.system(size: 17, weight: .semibold))
                    Spacer()
                    CloseButton(size: 28) { dismiss() }
                }
                .padding(.top, 22)

                let done = weekTasks.filter(\.isComplete).count
                HStack(spacing: 12) {
                    statCard(
                        title: tr("This week"),
                        value: "\(done)/\(weekTasks.count)",
                        caption: tr("tasks done"),
                        icon: "checkmark.circle.fill",
                        tint: Flag.hobby.color
                    )
                    statCard(
                        title: tr("Streak"),
                        value: "\(currentStreak)",
                        caption: tr("days in a row"),
                        icon: "flame.fill",
                        tint: Flag.work.color
                    )
                }
                .padding(.top, 24)

                Text(currentStreak > 0 ? tr("Keep going — don't break the chain!") : tr("Finish a task today to start a streak."))
                    .font(.system(size: 13))
                    .foregroundStyle(Theme.subtle)
                    .padding(.top, 12)

                HStack {
                    Text(tr("Best streak"))
                    Spacer()
                    Text("\(bestStreak) \(tr("days"))")
                        .fontWeight(.semibold)
                }
                .font(.system(size: 14))
                .padding(.horizontal, 14)
                .frame(height: 46)
                .background(Theme.card)
                .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                .padding(.top, 16)

                Text(tr("Done by day"))
                    .font(.system(size: 15, weight: .medium))
                    .padding(.top, 28)

                Chart {
                    ForEach(Array(weekDays.enumerated()), id: \.offset) { i, day in
                        let count = weekTasks.filter { $0.isComplete && cal.isDate($0.date, inSameDayAs: day) }.count
                        BarMark(
                            x: .value("Day", tr(dayLabels[i])),
                            y: .value("Done", count)
                        )
                        .foregroundStyle(cal.isDate(day, inSameDayAs: today) ? Theme.brown : Theme.beige)
                        .cornerRadius(6)
                    }
                }
                .chartYAxis {
                    AxisMarks(position: L10n.isArabic ? .trailing : .leading, values: .automatic(desiredCount: 3))
                }
                .frame(height: 170)
                .padding(.top, 12)

                Text(tr("Done by flag"))
                    .font(.system(size: 15, weight: .medium))
                    .padding(.top, 28)

                VStack(spacing: 10) {
                    let maxCount = max(Flag.allCases.map { f in weekTasks.filter { $0.flag == f && $0.isComplete }.count }.max() ?? 0, 1)
                    ForEach(Flag.allCases) { flag in
                        let count = weekTasks.filter { $0.flag == flag && $0.isComplete }.count
                        HStack(spacing: 10) {
                            Image(systemName: flag.icon)
                                .font(.system(size: 13))
                                .foregroundStyle(flag.iconColor)
                                .frame(width: 20)
                            Text(flag.title)
                                .font(.system(size: 13))
                                .frame(width: 72, alignment: .leading)
                            GeometryReader { geo in
                                Capsule().fill(Theme.card)
                                    .overlay(alignment: .leading) {
                                        Capsule().fill(flag.color)
                                            .frame(width: max(geo.size.width * CGFloat(count) / CGFloat(maxCount), count > 0 ? 8 : 0))
                                    }
                            }
                            .frame(height: 8)
                            Text("\(count)")
                                .font(.system(size: 13, weight: .semibold).monospacedDigit())
                                .frame(width: 24, alignment: .trailing)
                        }
                    }
                }
                .padding(.top, 14)
                .padding(.bottom, 30)
            }
            .padding(.horizontal, 22)
        }
        .scrollIndicators(.hidden)
        .background(Theme.bg)
        .presentationDetents([.large])
        .presentationDragIndicator(.visible)
        .environment(\.layoutDirection, L10n.isArabic ? .rightToLeft : .leftToRight)
        .environment(\.locale, L10n.isArabic ? Locale(identifier: "ar@numbers=latn") : Locale(identifier: "en"))
    }

    private func statCard(title: String, value: String, caption: String, icon: String, tint: Color) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack(spacing: 6) {
                Image(systemName: icon).foregroundStyle(tint)
                Text(title).foregroundStyle(Theme.ink.opacity(0.7))
            }
            .font(.system(size: 13, weight: .medium))
            Text(value)
                .font(.system(size: 30, weight: .bold).monospacedDigit())
            Text(caption)
                .font(.system(size: 12))
                .foregroundStyle(Theme.subtle)
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Theme.card)
        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
    }
}
