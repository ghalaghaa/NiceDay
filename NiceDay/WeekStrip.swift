import SwiftUI

struct WeekStrip: View {
    @Binding var selectedDate: Date
    let tasks: [TaskItem]

    private let labels = ["SUN", "MON", "TUE", "WED", "THUR", "FRI", "SAT"]
    private let cal = Calendar.app

    private var days: [Date] {
        let start = cal.dateInterval(of: .weekOfYear, for: selectedDate)!.start
        return (0..<7).map { cal.date(byAdding: .day, value: $0, to: start)! }
    }

    var body: some View {
        HStack(spacing: 11) {
            ForEach(Array(days.enumerated()), id: \.element) { index, day in
                VStack(spacing: 7) {
                    Text(tr(labels[index]))
                        .font(.system(size: 8, weight: .semibold))
                        .foregroundStyle(Theme.ink.opacity(0.75))
                    DayPill(
                        number: cal.component(.day, from: day),
                        isSelected: cal.isDate(day, inSameDayAs: selectedDate),
                        dots: tasks
                            .filter { cal.isDate($0.date, inSameDayAs: day) }
                            .prefix(5)
                            .map(\.flag.color)
                    )
                    .contentShape(Rectangle())
                    .onTapGesture {
                        withAnimation(.snappy) { selectedDate = day }
                    }
                }
                .frame(maxWidth: .infinity)
            }
        }
        .gesture(
            DragGesture(minimumDistance: 25).onEnded { value in
                guard abs(value.translation.width) > abs(value.translation.height) else { return }
                let shift = value.translation.width < 0 ? 7 : -7
                withAnimation(.snappy) {
                    selectedDate = cal.date(byAdding: .day, value: shift, to: selectedDate)!
                }
            }
        )
    }
}

private struct DayPill: View {
    let number: Int
    let isSelected: Bool
    let dots: [Color]

    var body: some View {
        ZStack(alignment: .bottom) {
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .fill(Theme.card)
                .frame(height: 102)

            VStack(spacing: 0) {
                Spacer(minLength: 10)
                VStack(spacing: 3) {
                    ForEach(Array(dots.enumerated()), id: \.offset) { _, color in
                        Circle().fill(color).frame(width: 7, height: 7)
                    }
                }
                Color.clear.frame(height: 46)
            }
            .frame(height: 102)

            ZStack {
                if isSelected {
                    Circle()
                        .fill(Theme.beige)
                        .frame(width: 42, height: 42)
                        .transition(.scale.combined(with: .opacity))
                }
                Text("\(number)")
                    .font(.system(size: 10, weight: .medium))
                    .foregroundStyle(Theme.ink.opacity(0.8))
            }
            .frame(height: 42)
        }
    }
}
