import SwiftUI

/// Small white card with a grabber, title and close button (used for Flag and Steps).
struct PopCard<Content: View>: View {
    let title: String
    var width: CGFloat = 150
    let onClose: () -> Void
    @ViewBuilder let content: Content

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Grabber().padding(.top, 7)
            HStack {
                Text(title)
                    .font(.system(size: 17, weight: .semibold))
                Spacer()
                CloseButton(size: 26, action: onClose)
            }
            .padding(.top, 4)
            content
                .padding(.top, 12)
                .padding(.bottom, 12)
        }
        .padding(.horizontal, 14)
        .frame(width: width)
        .background(Theme.bg)
        .clipShape(RoundedRectangle(cornerRadius: 4, style: .continuous))
        .shadow(color: Theme.shadow.opacity(0.14), radius: 8, x: 0, y: 2)
    }
}

struct FlagCard: View {
    let onSelect: (Flag) -> Void
    let onClose: () -> Void

    var body: some View {
        PopCard(title: tr("Flag:"), onClose: onClose) {
            VStack(alignment: .leading, spacing: 0) {
                ForEach(Flag.allCases) { flag in
                    Button { onSelect(flag) } label: {
                        HStack(spacing: 14) {
                            Image(systemName: flag.icon)
                                .font(.system(size: 17, weight: .medium))
                                .foregroundStyle(flag.iconColor)
                                .frame(width: 22)
                            Text(flag.title)
                                .font(.system(size: 12, weight: .bold))
                                .foregroundStyle(flag.titleColor)
                                .lineLimit(1)
                                .fixedSize()
                            Spacer(minLength: 0)
                        }
                        .frame(height: 38)
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }
}

struct StepsCard: View {
    let task: TaskItem
    let onClose: () -> Void

    var body: some View {
        PopCard(title: tr("Steps:"), onClose: onClose) {
            VStack(alignment: .leading, spacing: 0) {
                ForEach(task.orderedSteps) { step in
                    Button {
                        withAnimation(.easeInOut) { step.isDone.toggle() }
                    } label: {
                        HStack(spacing: 10) {
                            Image(systemName: step.isDone ? "checkmark.circle" : "circle")
                                .font(.system(size: 15, weight: .light))
                                .foregroundStyle(Theme.ink.opacity(0.7))
                            Text(step.title)
                                .font(.system(size: 13, weight: .medium))
                                .foregroundStyle(Theme.ink.opacity(0.85))
                                .lineLimit(1)
                            Spacer(minLength: 0)
                        }
                        .frame(height: 40)
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }
}
