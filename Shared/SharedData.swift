import SwiftUI
import WidgetKit

extension Color {
    init(hex: UInt32, opacity: Double = 1) {
        self.init(.sRGB,
                  red: Double((hex >> 16) & 0xFF) / 255,
                  green: Double((hex >> 8) & 0xFF) / 255,
                  blue: Double(hex & 0xFF) / 255,
                  opacity: opacity)
    }

    /// One color in Light Mode, another in Dark Mode.
    static func adaptive(_ light: UInt32, _ dark: UInt32) -> Color {
        Color(UIColor { traits in
            UIColor(Color(hex: traits.userInterfaceStyle == .dark ? dark : light))
        })
    }
}

/// A task as the widget sees it.
struct WidgetTask: Codable, Identifiable, Hashable {
    var id: UUID
    var title: String
    var flagRaw: String
    var date: Date
    var startMinutes: Int
    var progress: Double

    var isDone: Bool { progress >= 1 }

    var color: Color {
        switch flagRaw {
        case "home": Color(hex: 0x2F86EB)
        case "work": Color(hex: 0xF2A23A)
        case "mandatory": Color(hex: 0xE5383B)
        case "hobby": Color(hex: 0x2DBE4E)
        default: Color(hex: 0x8E8E93)
        }
    }
}

struct WidgetSnapshot: Codable {
    var tasks: [WidgetTask] = []
    var arabic = false
    var name = ""
}

/// Hands the coming days' tasks from the app to the widget through the App Group.
enum WidgetStore {
    static let appGroup = "group.com.example.niceday"
    private static let key = "widgetSnapshot"
    static let kind = "TodayTasksWidget"

    static func save(_ snapshot: WidgetSnapshot) {
        guard let data = try? JSONEncoder().encode(snapshot) else { return }
        UserDefaults(suiteName: appGroup)?.set(data, forKey: key)
        WidgetCenter.shared.reloadTimelines(ofKind: kind)
    }

    static func load() -> WidgetSnapshot {
        guard let data = UserDefaults(suiteName: appGroup)?.data(forKey: key),
              let snap = try? JSONDecoder().decode(WidgetSnapshot.self, from: data) else { return WidgetSnapshot() }
        return snap
    }
}
