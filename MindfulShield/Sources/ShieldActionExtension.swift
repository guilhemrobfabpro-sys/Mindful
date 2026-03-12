import ManagedSettings
import ManagedSettingsUI
import UserNotifications

/// Handles user interactions with the shield overlay
class ShieldActionExtension: ShieldActionDelegate {

    private let defaults = UserDefaults(suiteName: "group.com.mindful.app")

    override func handle(
        action: ShieldAction,
        for application: ApplicationToken,
        completionHandler: @escaping (ShieldActionResponse) -> Void
    ) {
        switch action {
        case .primaryButtonPressed:
            // "Open Mindful" — send a local notification that deep-links to the friction flow
            sendFrictionNotification()
            // Defer to allow the app to dismiss
            completionHandler(.defer)

        case .secondaryButtonPressed:
            // "I'll do something else" — user chose to walk away (friction completed)
            recordCompletion()
            completionHandler(.close)

        @unknown default:
            completionHandler(.close)
        }
    }

    override func handle(
        action: ShieldAction,
        for webDomain: WebDomainToken,
        completionHandler: @escaping (ShieldActionResponse) -> Void
    ) {
        switch action {
        case .primaryButtonPressed:
            sendFrictionNotification()
            completionHandler(.defer)
        case .secondaryButtonPressed:
            recordCompletion()
            completionHandler(.close)
        @unknown default:
            completionHandler(.close)
        }
    }

    private func sendFrictionNotification() {
        let content = UNMutableNotificationContent()
        content.title = "Mindful"
        content.body = "Tap to start your mindful pause"
        content.sound = .default
        content.categoryIdentifier = "friction_redirect"

        // Determine friction level from open count
        let openCount = (defaults?.integer(forKey: todayOpenCountKey) ?? 0) + 1
        defaults?.set(openCount, forKey: todayOpenCountKey)

        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: 0.5, repeats: false)
        let request = UNNotificationRequest(
            identifier: "friction_\(UUID().uuidString)",
            content: content,
            trigger: trigger
        )

        UNUserNotificationCenter.current().add(request)
    }

    private func recordCompletion() {
        // Record that user chose not to open the app (friction completed)
        let key = "completedFriction_\(dateKey)"
        let current = defaults?.integer(forKey: key) ?? 0
        defaults?.set(current + 1, forKey: key)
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
