import DeviceActivity
import ManagedSettings
import UserNotifications

/// Monitors device activity and triggers friction events when thresholds are reached
class DeviceActivityMonitorExtension: DeviceActivityMonitor {

    private let store = ManagedSettingsStore()
    private let defaults = UserDefaults(suiteName: "group.com.mindful.app")

    // MARK: - Interval Events

    override func intervalDidStart(for activity: DeviceActivityName) {
        // Reset daily counters at the start of each monitoring interval
        if activity.rawValue == "mindful_daily" {
            defaults?.set(0, forKey: todayOpenCountKey)
        }

        // Apply shielding when bedtime starts
        if activity.rawValue == "mindful_bedtime" {
            applyBedtimeShielding()
        }
    }

    override func intervalDidEnd(for activity: DeviceActivityName) {
        // Remove bedtime shielding when bedtime ends
        if activity.rawValue == "mindful_bedtime" {
            // Shielding continues via main schedule
        }
    }

    // MARK: - Threshold Events

    override func eventDidReachThreshold(_ event: DeviceActivityEvent.Name, activity: DeviceActivityName) {
        // User has been on a monitored app for too long (20+ minutes)
        // Trigger a higher friction level
        sendThresholdNotification()
    }

    override func intervalWillStartWarning(for activity: DeviceActivityName) {
        // Optional: warn before bedtime starts
        if activity.rawValue == "mindful_bedtime" {
            sendBedtimeWarning()
        }
    }

    override func intervalWillEndWarning(for activity: DeviceActivityName) {
        // No action needed
    }

    // MARK: - Helpers

    private func applyBedtimeShielding() {
        // Load saved app selection from shared UserDefaults
        if let data = defaults?.data(forKey: "selectedApps") {
            // The main app's ScreenTimeService already manages the store
            // Here we can increase friction levels during bedtime
            defaults?.set(true, forKey: "isBedtimeActive")
        }
    }

    private func sendThresholdNotification() {
        let content = UNMutableNotificationContent()
        content.title = "Time check"
        content.body = "You've been scrolling for 20+ minutes. Take a mindful pause?"
        content.sound = .default
        content.categoryIdentifier = "threshold_alert"

        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: 1, repeats: false)
        let request = UNNotificationRequest(
            identifier: "threshold_\(UUID().uuidString)",
            content: content,
            trigger: trigger
        )

        UNUserNotificationCenter.current().add(request)
    }

    private func sendBedtimeWarning() {
        let content = UNMutableNotificationContent()
        content.title = "Bedtime approaching"
        content.body = "Your wind-down time is about to begin. Consider wrapping up."
        content.sound = .default

        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: 1, repeats: false)
        let request = UNNotificationRequest(
            identifier: "bedtime_warning",
            content: content,
            trigger: trigger
        )

        UNUserNotificationCenter.current().add(request)
    }

    private var todayOpenCountKey: String {
        "todayOpenCount_\(dateKey)"
    }

    private var dateKey: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        return formatter.string(from: Date())
    }
}
