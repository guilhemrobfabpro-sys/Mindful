import Foundation
import UserNotifications
import SwiftUI

@MainActor
final class NotificationService: ObservableObject {
    static let shared = NotificationService()

    @Published var isAuthorized = false

    private let center = UNUserNotificationCenter.current()
    private let defaults = UserDefaults(suiteName: "group.com.mindful.app") ?? .standard

    // Notification time defaults
    var morningChallengeHour: Int {
        get { defaults.object(forKey: "morningChallengeHour") as? Int ?? 8 }
        set { defaults.set(newValue, forKey: "morningChallengeHour") }
    }

    var recapHour: Int {
        get { defaults.object(forKey: "recapHour") as? Int ?? 20 }
        set { defaults.set(newValue, forKey: "recapHour") }
    }

    var streakReminderEnabled: Bool {
        get { defaults.object(forKey: "streakReminderEnabled") as? Bool ?? true }
        set { defaults.set(newValue, forKey: "streakReminderEnabled") }
    }

    var milestoneNotificationsEnabled: Bool {
        get { defaults.object(forKey: "milestoneNotificationsEnabled") as? Bool ?? true }
        set { defaults.set(newValue, forKey: "milestoneNotificationsEnabled") }
    }

    private init() {
        checkAuthorization()
    }

    // MARK: - Authorization

    func requestAuthorization() async -> Bool {
        do {
            let granted = try await center.requestAuthorization(options: [.alert, .sound, .badge])
            isAuthorized = granted
            if granted {
                scheduleRecurringNotifications()
            }
            return granted
        } catch {
            return false
        }
    }

    func checkAuthorization() {
        center.getNotificationSettings { [weak self] settings in
            DispatchQueue.main.async {
                self?.isAuthorized = settings.authorizationStatus == .authorized
            }
        }
    }

    // MARK: - Schedule Recurring Notifications

    func scheduleRecurringNotifications() {
        // Remove all pending notifications and reschedule
        center.removeAllPendingNotificationRequests()

        scheduleMorningChallenge()
        scheduleEndOfDayRecap()
        if streakReminderEnabled {
            scheduleStreakReminder()
        }
        scheduleWeeklyCBTReminder()
    }

    // Morning Challenge — 08:00 (default)
    private func scheduleMorningChallenge() {
        let content = UNMutableNotificationContent()
        content.title = NSLocalizedString("notification.morning.title", comment: "")
        content.body = NSLocalizedString("notification.morning.body", comment: "")
        content.sound = .default
        content.categoryIdentifier = "morning_challenge"

        var dateComponents = DateComponents()
        dateComponents.hour = morningChallengeHour
        dateComponents.minute = 0

        let trigger = UNCalendarNotificationTrigger(dateMatching: dateComponents, repeats: true)
        let request = UNNotificationRequest(identifier: "morning_challenge", content: content, trigger: trigger)

        center.add(request)
    }

    // End-of-Day Recap — 20:00 (default)
    private func scheduleEndOfDayRecap() {
        let content = UNMutableNotificationContent()
        content.title = NSLocalizedString("notification.recap.title", comment: "")
        content.body = NSLocalizedString("notification.recap.body", comment: "")
        content.sound = .default
        content.categoryIdentifier = "end_of_day_recap"

        var dateComponents = DateComponents()
        dateComponents.hour = recapHour
        dateComponents.minute = 0

        let trigger = UNCalendarNotificationTrigger(dateMatching: dateComponents, repeats: true)
        let request = UNNotificationRequest(identifier: "end_of_day_recap", content: content, trigger: trigger)

        center.add(request)
    }

    // Streak At Risk — 18:00 if no activity
    private func scheduleStreakReminder() {
        let content = UNMutableNotificationContent()
        content.title = NSLocalizedString("notification.streak.title", comment: "")
        content.body = NSLocalizedString("notification.streak.body", comment: "")
        content.sound = .default
        content.categoryIdentifier = "streak_reminder"

        var dateComponents = DateComponents()
        dateComponents.hour = 18
        dateComponents.minute = 0

        let trigger = UNCalendarNotificationTrigger(dateMatching: dateComponents, repeats: true)
        let request = UNNotificationRequest(identifier: "streak_reminder", content: content, trigger: trigger)

        center.add(request)
    }

    // Weekly CBT Reminder — Monday 09:00
    private func scheduleWeeklyCBTReminder() {
        let content = UNMutableNotificationContent()
        content.title = NSLocalizedString("notification.cbt.title", comment: "")
        content.body = NSLocalizedString("notification.cbt.body", comment: "")
        content.sound = .default
        content.categoryIdentifier = "weekly_cbt"

        var dateComponents = DateComponents()
        dateComponents.weekday = 2 // Monday
        dateComponents.hour = 9
        dateComponents.minute = 0

        let trigger = UNCalendarNotificationTrigger(dateMatching: dateComponents, repeats: true)
        let request = UNNotificationRequest(identifier: "weekly_cbt", content: content, trigger: trigger)

        center.add(request)
    }

    // MARK: - Friction Notification (from Shield)

    func sendFrictionNotification(level: Int) {
        let content = UNMutableNotificationContent()
        content.title = NSLocalizedString("notification.friction.title", comment: "")

        switch level {
        case 1:
            content.body = NSLocalizedString("friction.nudge.message", comment: "")
        case 2:
            content.body = NSLocalizedString("friction.breathing.title", comment: "")
        case 3:
            content.body = NSLocalizedString("friction.cbt.title", comment: "")
        default:
            content.body = NSLocalizedString("friction.timedPause.title", comment: "")
        }

        content.sound = .default
        content.categoryIdentifier = "friction_\(level)"

        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: 0.5, repeats: false)
        let request = UNNotificationRequest(
            identifier: "friction_\(UUID().uuidString)",
            content: content,
            trigger: trigger
        )

        center.add(request)
    }

    // MARK: - Milestone Notification

    func sendMilestoneNotification(days: Int) {
        guard milestoneNotificationsEnabled else { return }

        let content = UNMutableNotificationContent()
        content.title = "🎉 \(days)-Day Streak!"
        content.body = "You've been mindful for \(days) days straight. That's real progress."
        content.sound = .default

        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: 1, repeats: false)
        let request = UNNotificationRequest(
            identifier: "milestone_\(days)",
            content: content,
            trigger: trigger
        )

        center.add(request)
    }

    // MARK: - Parent Bypass Notification

    func sendParentBypassNotification(childName: String, appCategory: String, time: String) {
        let content = UNMutableNotificationContent()
        content.title = NSLocalizedString("notification.parent.bypass.title", comment: "")
        content.body = "\(childName) bypassed a friction moment on \(appCategory) at \(time)."
        content.sound = .default
        content.categoryIdentifier = "parent_bypass"

        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: 1, repeats: false)
        let request = UNNotificationRequest(
            identifier: "parent_bypass_\(UUID().uuidString)",
            content: content,
            trigger: trigger
        )

        center.add(request)
    }
}
