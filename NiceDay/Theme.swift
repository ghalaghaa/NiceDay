import SwiftUI



enum Theme {
    static let bg = Color.adaptive(0xFFFFFF, 0x000000)
    static let ink = Color.adaptive(0x000000, 0xFFFFFF)
    static let shadow = Color.adaptive(0x000000, 0x000000)
    static let card = Color.adaptive(0xF5F5F5, 0x1C1C1E)
    static let field = Color.adaptive(0xF4F4F4, 0x1F1F22)
    static let beige = Color.adaptive(0xE4DCCD, 0x4A4237)
    static let brown = Color.adaptive(0x8B7355, 0xB0936E)
    static let subtle = Color.adaptive(0x9A9A9A, 0x8E8E93)
    static let closeBg = Color.adaptive(0xEDEDEE, 0x2C2C2E)
    static let editGray = Color(hex: 0x9E9E9E)
    static let deleteRed = Color(hex: 0xE5484D)
    static let star = Color(hex: 0xF5B400)
}

enum Appearance: String, CaseIterable, Identifiable {
    case system, light, dark
    static let key = "appearance"
    var id: String { rawValue }
    var title: String {
        switch self {
        case .system: tr("Automatic")
        case .light: tr("Light")
        case .dark: tr("Dark")
        }
    }
    var scheme: ColorScheme? {
        switch self {
        case .system: nil
        case .light: .light
        case .dark: .dark
        }
    }
}

struct CloseButton: View {
    var size: CGFloat = 24
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Image(systemName: "xmark")
                .font(.system(size: size * 0.4, weight: .semibold))
                .foregroundStyle(Color(hex: 0x8E8E93))
                .frame(width: size, height: size)
                .background(Circle().fill(Theme.closeBg))
        }
        .buttonStyle(.plain)
    }
}

extension String {
    /// True when the first letter is Arabic (or another right-to-left script).
    var isRTL: Bool {
        for scalar in unicodeScalars {
            switch scalar.value {
            case 0x0590...0x08FF, 0xFB1D...0xFDFF, 0xFE70...0xFEFF: return true
            case 0x41...0x5A, 0x61...0x7A, 0xC0...0x24F: return false
            default: continue
            }
        }
        return false
    }
}

/// Text field that aligns right when the user types Arabic.
struct SmartTextField: View {
    let placeholder: String
    @Binding var text: String

    init(_ placeholder: String, text: Binding<String>) {
        self.placeholder = placeholder
        self._text = text
    }

    /// Arabic text sits on the right, English on the left, whatever the app language.
    private var alignment: TextAlignment {
        let wantsRight = text.isEmpty ? L10n.isArabic : text.isRTL
        return wantsRight == L10n.isArabic ? .leading : .trailing
    }

    var body: some View {
        TextField(placeholder, text: $text)
            .multilineTextAlignment(alignment)
            .autocorrectionDisabled(false)
    }
}

struct Grabber: View {
    var body: some View {
        Capsule()
            .fill(Color.gray.opacity(0.45))
            .frame(width: 24, height: 3)
            .frame(maxWidth: .infinity)
    }
}
