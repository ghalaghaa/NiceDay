import Foundation
import UserNotifications

enum Reminders {
    @discardableResult
    static func requestPermission() async -> Bool {
        let center = UNUserNotificationCenter.current()
        let settings = await center.notificationSettings()
        switch settings.authorizationStatus {
        case .authorized, .provisional, .ephemeral: return true
        case .denied: return false
        default:
            return (try? await center.requestAuthorization(options: [.alert, .sound, .badge])) ?? false
        }
    }

    static func schedule(for task: TaskItem) {
        cancel(id: task.id)
        guard let at = task.reminderAt, at > .now else { return }

        let content = UNMutableNotificationContent()
        content.title = task.title
        content.body = tr("Time for your task ⏰")
        content.sound = .default

        let parts = Calendar.current.dateComponents([.year, .month, .day, .hour, .minute], from: at)
        let trigger = UNCalendarNotificationTrigger(dateMatching: parts, repeats: false)
        let request = UNNotificationRequest(identifier: task.id.uuidString, content: content, trigger: trigger)
        UNUserNotificationCenter.current().add(request)
    }

    static func cancel(id: UUID) {
        UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: [id.uuidString])
    }

    /// "2d 4h", "3h 15m" or "12:05" (minutes:seconds) — nil once the time has passed.
    static func countdownText(to target: Date, from now: Date) -> String? {
        let left = Int(target.timeIntervalSince(now))
        guard left > 0 else { return nil }
        let d = left / 86_400, h = (left % 86_400) / 3_600, m = (left % 3_600) / 60, s = left % 60
        let (dU, hU, mU) = L10n.isArabic ? ("ي", "س", "د") : ("d", "h", "m")
        if d > 0 { return "\(d)\(dU) \(h)\(hU)" }
        if h > 0 { return "\(h)\(hU) \(m)\(mU)" }
        return String(format: "%02d:%02d", m, s)
    }
}
