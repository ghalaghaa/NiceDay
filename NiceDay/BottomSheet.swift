import SwiftUI
import UIKit

/// White bottom sheet with a grabber; drag down to dismiss. No gray dimming behind it.
struct BottomSheet<Content: View>: View {
    var heightFraction: CGFloat = 0.66
    let onDismiss: () -> Void
    @ViewBuilder let content: Content

    @State private var drag: CGFloat = 0

    private var height: CGFloat { UIScreen.main.bounds.height * heightFraction }

    var body: some View {
        VStack(spacing: 0) {
            Capsule()
                .fill(Color(hex: 0xC7C7CC))
                .frame(width: 36, height: 5)
                .padding(.top, 6)
                .frame(maxWidth: .infinity)
                .frame(height: 24)
                .contentShape(Rectangle())
                .gesture(dragGesture)
            content
        }
        .frame(maxHeight: height)
        .background(
            UnevenRoundedRectangle(topLeadingRadius: 18, topTrailingRadius: 18, style: .continuous)
                .fill(Theme.bg)
                .shadow(color: Theme.shadow.opacity(0.06), radius: 12, y: -2)
                .ignoresSafeArea(edges: .bottom)
        )
        .padding(.top, 60)
        .offset(y: max(0, drag))
    }

    private var dragGesture: some Gesture {
        DragGesture()
            .onChanged { drag = $0.translation.height }
            .onEnded { value in
                if value.translation.height > 120 || value.predictedEndTranslation.height > 250 {
                    onDismiss()
                } else {
                    withAnimation(.spring(response: 0.3, dampingFraction: 0.85)) { drag = 0 }
                }
            }
    }
}
