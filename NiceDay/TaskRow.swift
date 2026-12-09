import SwiftUI

struct TaskRow: View {
    let task: TaskItem
    var showDate = false
    let onTap: () -> Void
    let onEdit: () -> Void

    var body: some View {
        let progress = task.progress
        let complete = task.isComplete

        ZStack(alignment: .leading) {
            GeometryReader { geo in
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .fill(task.flag.fill)
                    .frame(width: geo.size.width * progress)
            }

            if complete {
                Text(tr("well Done!"))
                    .font(.system(size: 15, weight: .black))
                    .foregroundStyle(Theme.ink.opacity(0.85))
                    .frame(maxWidth: .infinity)
                    .transition(.opacity)
            }

            HStack(spacing: 0) {
                ZStack {
                    Circle().fill(complete ? Theme.bg.opacity(0.35) : task.flag.soft)
                    Image(systemName: task.flag.icon)
                        .font(.system(size: 17, weight: .medium))
                        .foregroundStyle(task.flag.iconColor)
                }
                .frame(width: 38, height: 38)
                .padding(.trailing, 24)

                if !complete {
                    VStack(alignment: .leading, spacing: 2) {
                        HStack(spacing: 5) {
                            Text(task.title)
                                .font(.system(size: 15, weight: .medium))
                                .foregroundStyle(Theme.ink.opacity(0.85))
                                .lineLimit(1)
                            if task.repeatRule != .none {
                                Image(systemName: "arrow.triangle.2.circlepath")
                                    .font(.system(size: 10, weight: .semibold))
                                    .foregroundStyle(Theme.ink.opacity(0.45))
                            }
                            if task.isFavorite {
                                Image(systemName: "star.fill")
                                    .font(.system(size: 10))
                                    .foregroundStyle(Theme.star)
                            }
                        }
                        if showDate {
                            Text(TaskEditorSheet.dateText(task.date))
                                .font(.system(size: 11))
                                .foregroundStyle(Theme.subtle)
                        } else if task.hasTime || task.movedFrom != nil {
                            HStack(spacing: 6) {
                                if let time = task.timeText {
                                    Text(time)
                                        .foregroundStyle(Theme.subtle)
                                }
                                if let from = task.movedFrom {
                                    Text(tr("Moved from") + " " + TaskEditorSheet.dateText(from))
                                        .foregroundStyle(Color(hex: 0xC27C1E))
                                }
                            }
                            .font(.system(size: 11))
                            .lineLimit(1)
                        }
                    }
                    .transition(.opacity)
                }

                Spacer(minLength: 6)

                if !complete, let at = task.reminderAt {
                    CountdownBadge(target: at)
                }

                Button(action: onEdit) {
                    Image(systemName: "pencil")
                        .font(.system(size: 16, weight: .regular))
                        .foregroundStyle(Theme.ink.opacity(0.6))
                        .frame(width: 36, height: 36)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
            }
            .padding(.leading, 9)
            .padding(.trailing, 6)
        }
        .frame(height: 62)
        .background(Theme.card)
        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
        .contentShape(Rectangle())
        .onTapGesture(perform: onTap)
        .animation(.easeInOut(duration: 0.35), value: progress)
    }
}

/// Live countdown to the task's reminder.
struct CountdownBadge: View {
    let target: Date

    var body: some View {
        TimelineView(.periodic(from: .now, by: 1)) { context in
            if let text = Reminders.countdownText(to: target, from: context.date) {
                HStack(spacing: 3) {
                    Image(systemName: "bell.fill")
                        .font(.system(size: 9))
                    Text(text)
                        .font(.system(size: 11, weight: .semibold).monospacedDigit())
                }
                .foregroundStyle(Theme.ink.opacity(0.6))
                .padding(.horizontal, 8)
                .padding(.vertical, 4)
                .background(Capsule().fill(Theme.bg.opacity(0.75)))
            }
        }
    }
}

/// Row that reveals Delete when swiped toward the start (left in English, right in Arabic).
struct SwipeRow<Content: View>: View {
    let id: UUID
    @Binding var openID: UUID?
    let onDelete: () -> Void
    @ViewBuilder let content: Content

    @Environment(\.layoutDirection) private var direction
    @State private var drag: CGFloat = 0
    private let actionsWidth: CGFloat = 60
    private var isOpen: Bool { openID == id }
    /// +1 in English, -1 in Arabic: converts screen x to "toward-the-end" x.
    private var sign: CGFloat { direction == .rightToLeft ? -1 : 1 }

    /// Offset in reading direction: 0 closed, negative when open.
    private var offset: CGFloat {
        let base = isOpen ? -actionsWidth : 0
        return min(0, max(-actionsWidth - 30, base + drag))
    }

    var body: some View {
        // Laid out left-to-right so offsets are plain screen points.
        ZStack(alignment: direction == .rightToLeft ? .leading : .trailing) {
            Button {
                openID = nil
                onDelete()
            } label: {
                Image(systemName: "trash.fill")
                    .font(.system(size: 15))
                    .foregroundStyle(.white)
                    .frame(width: actionsWidth, height: 62)
                    .background(
                        Group {
                            if direction == .rightToLeft {
                                UnevenRoundedRectangle(topLeadingRadius: 14, bottomLeadingRadius: 14, style: .continuous)
                                    .fill(Theme.deleteRed)
                            } else {
                                UnevenRoundedRectangle(bottomTrailingRadius: 14, topTrailingRadius: 14, style: .continuous)
                                    .fill(Theme.deleteRed)
                            }
                        }
                    )
            }
            .buttonStyle(.plain)
            .opacity(offset < -1 ? 1 : 0)
            .allowsHitTesting(isOpen)

            content
                .environment(\.layoutDirection, direction)
                .offset(x: offset * sign)
        }
        .environment(\.layoutDirection, .leftToRight)
        .simultaneousGesture(
            DragGesture(minimumDistance: 18, coordinateSpace: .global)
                .onChanged { value in
                    guard abs(value.translation.width) > abs(value.translation.height) else { return }
                    if openID != id && openID != nil { withAnimation(.snappy) { openID = nil } }
                    drag = value.translation.width * sign
                }
                .onEnded { value in
                    let t = value.translation.width * sign
                    let predicted = value.predictedEndTranslation.width * sign
                    let moved = min(t, predicted)
                    let final = (isOpen ? -actionsWidth : 0) + (isOpen ? t : moved)
                    withAnimation(.snappy) {
                        openID = final < -actionsWidth / 2 ? id : (isOpen ? nil : openID)
                        drag = 0
                    }
                }
        )
    }
}
