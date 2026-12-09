import SwiftUI

/// The day as an hourly schedule: timed tasks sit on the hours, the rest are listed above.
struct DayTimeline: View {
    let tasks: [TaskItem]
    let date: Date
    let onTap: (TaskItem) -> Void
    let onEdit: (TaskItem) -> Void

    private let hourHeight: CGFloat = 64
    private let labelWidth: CGFloat = 50

    private var timed: [TaskItem] { tasks.filter(\.hasTime).sorted { $0.startMinutes < $1.startMinutes } }
    private var untimed: [TaskItem] { tasks.filter { !$0.hasTime } }
    private var isToday: Bool { Calendar.app.isDateInToday(date) }

    private var startHour: Int {
        var h = 7
        if let first = timed.first { h = min(h, first.startMinutes / 60) }
        if isToday { h = min(h, Calendar.current.component(.hour, from: .now)) }
        return max(0, h)
    }
    private let endHour = 24

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            if !untimed.isEmpty {
                Text(tr("Anytime"))
                    .font(.system(size: 13))
                    .foregroundStyle(Theme.subtle)
                VStack(spacing: 10) {
                    ForEach(untimed) { task in
                        TaskRow(task: task, onTap: { onTap(task) }, onEdit: { onEdit(task) })
                    }
                }
                .padding(.bottom, 14)
            }
            grid
        }
    }

    private var grid: some View {
        GeometryReader { geo in
            let rtl = L10n.isArabic
            let lane = geo.size.width - labelWidth
            ZStack(alignment: .topLeading) {
                // Hour lines and labels.
                ForEach(startHour..<endHour, id: \.self) { h in
                    let y = CGFloat(h - startHour) * hourHeight
                    Text(TaskItem.clock(h * 60))
                        .font(.system(size: 10, weight: .medium))
                        .foregroundStyle(Theme.subtle)
                        .frame(width: labelWidth - 6, alignment: rtl ? .trailing : .leading)
                        .offset(x: rtl ? lane + 6 : 0, y: y - 6)
                    Rectangle()
                        .fill(Theme.card)
                        .frame(width: lane, height: 1)
                        .offset(x: rtl ? 0 : labelWidth, y: y)
                }

                // Task blocks, side by side when they overlap.
                ForEach(layout(), id: \.task.id) { item in
                    let colWidth = lane / CGFloat(item.columns)
                    let y = CGFloat(item.task.startMinutes - startHour * 60) / 60 * hourHeight
                    let h = max(CGFloat(item.task.endMinutes - item.task.startMinutes) / 60 * hourHeight, 30)
                    let x = rtl
                        ? lane - CGFloat(item.column + 1) * colWidth
                        : labelWidth + CGFloat(item.column) * colWidth
                    TimelineBlock(task: item.task, onTap: { onTap(item.task) }, onEdit: { onEdit(item.task) })
                        .environment(\.layoutDirection, rtl ? .rightToLeft : .leftToRight)
                        .frame(width: colWidth - 4, height: h - 2)
                        .offset(x: x + 2, y: y + 1)
                }

                // Now line.
                if isToday {
                    TimelineView(.periodic(from: .now, by: 60)) { ctx in
                        let cal = Calendar.current
                        let mins = cal.component(.hour, from: ctx.date) * 60 + cal.component(.minute, from: ctx.date)
                        let y = CGFloat(mins - startHour * 60) / 60 * hourHeight
                        HStack(spacing: 0) {
                            if !rtl { Circle().fill(Theme.deleteRed).frame(width: 7, height: 7) }
                            Rectangle().fill(Theme.deleteRed).frame(height: 1.5)
                            if rtl { Circle().fill(Theme.deleteRed).frame(width: 7, height: 7) }
                        }
                        .frame(width: lane + 4)
                        .offset(x: rtl ? -2 : labelWidth - 3, y: y - 3.5)
                        .allowsHitTesting(false)
                    }
                }
            }
            .frame(width: geo.size.width, height: geo.size.height, alignment: .topLeading)
            .environment(\.layoutDirection, .leftToRight)
        }
        .frame(height: CGFloat(endHour - startHour) * hourHeight)
    }

    private struct Placed { let task: TaskItem; let column: Int; let columns: Int }

    /// Puts overlapping tasks in columns.
    private func layout() -> [Placed] {
        var result: [Placed] = []
        var cluster: [(TaskItem, Int)] = []
        var columnEnds: [Int] = []
        var clusterEnd = -1

        func flush() {
            let n = max(columnEnds.count, 1)
            result += cluster.map { Placed(task: $0.0, column: $0.1, columns: n) }
            cluster = []; columnEnds = []; clusterEnd = -1
        }

        for t in timed {
            if t.startMinutes >= clusterEnd { flush() }
            if let free = columnEnds.firstIndex(where: { $0 <= t.startMinutes }) {
                columnEnds[free] = t.endMinutes
                cluster.append((t, free))
            } else {
                columnEnds.append(t.endMinutes)
                cluster.append((t, columnEnds.count - 1))
            }
            clusterEnd = max(clusterEnd, t.endMinutes)
        }
        flush()
        return result
    }
}

private struct TimelineBlock: View {
    let task: TaskItem
    let onTap: () -> Void
    let onEdit: () -> Void

    var body: some View {
        let done = task.isComplete
        HStack(spacing: 0) {
            Rectangle().fill(task.flag.color).frame(width: 4)
            VStack(alignment: .leading, spacing: 2) {
                HStack(spacing: 4) {
                    if done {
                        Image(systemName: "checkmark.circle.fill")
                            .font(.system(size: 11))
                            .foregroundStyle(task.flag.color)
                    }
                    Text(task.title)
                        .font(.system(size: 13, weight: .medium))
                        .foregroundStyle(Theme.ink.opacity(done ? 0.45 : 0.85))
                        .strikethrough(done)
                        .lineLimit(1)
                }
                if let time = task.timeText {
                    Text(time)
                        .font(.system(size: 10))
                        .foregroundStyle(Theme.ink.opacity(0.5))
                        .lineLimit(1)
                }
            }
            .padding(.horizontal, 8)
            .padding(.vertical, 4)
            Spacer(minLength: 0)
            Button(action: onEdit) {
                Image(systemName: "pencil")
                    .font(.system(size: 12))
                    .foregroundStyle(Theme.ink.opacity(0.55))
                    .frame(width: 28, height: 28)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
        }
        .frame(maxHeight: .infinity, alignment: .top)
        .background(task.flag.soft)
        .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
        .contentShape(Rectangle())
        .onTapGesture(perform: onTap)
    }
}
