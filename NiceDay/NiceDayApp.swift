import SwiftUI
import SwiftData
import UserNotifications

final class AppDelegate: NSObject, UIApplicationDelegate, UNUserNotificationCenterDelegate {
    func application(_ application: UIApplication,
                     didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]? = nil) -> Bool {
        UNUserNotificationCenter.current().delegate = self
        return true
    }

    // Show reminders even while the app is open.
    func userNotificationCenter(_ center: UNUserNotificationCenter,
                                willPresent notification: UNNotification) async -> UNNotificationPresentationOptions {
        [.banner, .sound, .list]
    }
}

@main
struct NiceDayApp: App {
    @UIApplicationDelegateAdaptor(AppDelegate.self) private var appDelegate

    /// Saved on the phone; also synced through iCloud once the app has the iCloud
    /// capability (CloudKit), which needs the Apple Developer account.
    private let container: ModelContainer = {
        let config = ModelConfiguration(groupContainer: .none, cloudKitDatabase: .automatic)
        do {
            return try ModelContainer(for: TaskItem.self, TaskStep.self, configurations: config)
        } catch {
            // Never lose the app over sync: fall back to a local-only store.
            let local = ModelConfiguration(groupContainer: .none, cloudKitDatabase: .none)
            return try! ModelContainer(for: TaskItem.self, TaskStep.self, configurations: local)
        }
    }()

    var body: some Scene {
        WindowGroup {
            #if DEBUG
            if ProcessInfo.processInfo.arguments.contains("-widgetPreview") {
                WidgetPreviewScreen()
            } else {
                RootView()
            }
            #else
            RootView()
            #endif
        }
        .modelContainer(container)
    }
}
