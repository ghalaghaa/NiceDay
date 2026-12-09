import SwiftUI

extension Color {
    init(hex: UInt32, opacity: Double = 1) {
        self.init(.sRGB,
                  red: Double((hex >> 16) & 0xFF) / 255,
                  green: Double((hex >> 8) & 0xFF) / 255,
                  blue: Double(hex & 0xFF) / 255,
                  opacity: opacity)
    }
}

enum Theme {
    static let card = Color(hex: 0xF5F5F5)
    static let field = Color(hex: 0xF4F4F4)
    static let beige = Color(hex: 0xE4DCCD)
    static let brown = Color(hex: 0x8B7355)
    static let subtle = Color(hex: 0x9A9A9A)
    static let closeBg = Color(hex: 0xEDEDEE)
    static let editGray = Color(hex: 0x9E9E9E)
    static let deleteRed = Color(hex: 0xE5484D)
    static let star = Color(hex: 0xF5B400)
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
            .fill(Color.gray.opacity(0.35))
            .frame(width: 24, height: 3)
            .frame(maxWidth: .infinity)
    }
}
