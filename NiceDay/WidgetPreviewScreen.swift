#if DEBUG
import SwiftUI
import WidgetKit

/// Debug-only: shows the three widget sizes with the real data the app hands
/// the widget. Open by launching with the argument -widgetPreview.
struct WidgetPreviewScreen: View {
    private let entry = DayEntry.make(for: .now, WidgetStore.load())

    var body: some View {
        ZStack {
            LinearGradient(colors: [Color(hex: 0x3B1E54), Color(hex: 0xD1495B), Color(hex: 0x2E6FDB)],
                           startPoint: .topLeading, endPoint: .bottomTrailing)
                .ignoresSafeArea()
            VStack(spacing: 22) {
                label("شاشة القفل")
                TodayWidgetView(entry: entry, familyOverride: .accessoryRectangular)
                    .foregroundStyle(.white)
                    .padding(10)
                    .frame(width: 172, height: 76, alignment: .leading)
                    .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 18))
                    .environment(\.colorScheme, .dark)

                label("صغير")
                card(TodayWidgetView(entry: entry, familyOverride: .systemSmall), width: 158)

                label("متوسط")
                card(TodayWidgetView(entry: entry, familyOverride: .systemMedium), width: 338)
            }
        }
    }

    private func label(_ s: String) -> some View {
        Text(s).font(.system(size: 13, weight: .semibold)).foregroundStyle(.white.opacity(0.85))
    }

    private func card(_ v: some View, width: CGFloat) -> some View {
        v.padding(16)
            .frame(width: width, height: 158, alignment: .topLeading)
            .background(Color.adaptive(0xFFFFFF, 0x1C1C1E), in: RoundedRectangle(cornerRadius: 22, style: .continuous))
    }
}
#endif
