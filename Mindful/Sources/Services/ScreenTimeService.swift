import Foundation
import FamilyControls
import ManagedSettings
import DeviceActivity
import SwiftUI

@MainActor
final class ScreenTimeService: ObservableObject {
    static let shared = ScreenTimeService()

    @Published var isAuthorized = false
    @Published var selectedApps = FamilyActivitySelection()
    @Published var todayOpenCount: Int = 0

    private let center = AuthorizationCenter.shared
    private let store = ManagedSettingsStore()
    private let deviceActivityCenter = DeviceActivityCenter()
    private let defaults = UserDefaults(suiteName: "group.com.mindful.app") ?? .standard

    private init() {
        checkAuthorization()
        loadSavedSelection()
    }

    // MARK: - Authorization

    func requestAuthorization() async throws {
        try await center.requestAuthorization(for: .individual)
        isAuthorized = true
    }

    func checkAuthorization() {
        isAuthorized = center.authorizationStatus == .approved
    }

    // MARK: - App Selection

    func saveSelection(_ selection: FamilyActivitySelection) {
        selectedApps = selection
        // Encode and save to shared UserDefaults
        if let encoded = try? JSONEncoder().encode(selection) {
            defaults.set(encoded, forKey: "selectedApps")
        }
        applyShielding()
    }

    private func loadSavedSelection() {
        if let data = defaults.data(forKey: "selectedApps"),
           let selection = try? JSONDecoder().decode(FamilyActivitySelection.self, from: data) {
            selectedApps = selection
        }
    }

    // MARK: - Shield Management

    func applyShielding() {
        guard isAuthorized else { return }

        let applications = selectedApps.applicationTokens
        let categories = selectedApps.categoryTokens

        if applications.isEmpty && categories.isEmpty {
            store.clearAllSettings()
            return
        }

        store.shield.applications = applications.isEmpty ? nil : applications
        store.shield.applicationCategories = categories.isEmpty ? nil : .specific(categories)

        // Configure shield to show Mindful's custom UI
        store.shield.webDomains = selectedApps.webDomainTokens.isEmpty ? nil : selectedApps.webDomainTokens
    }

    func removeShielding() {
        store.clearAllSettings()
    }

    // MARK: - Device Activity Monitoring

    func startMonitoring() {
        guard isAuthorized else { return }

        // Monitor all day for threshold-based alerts
        let schedule = DeviceActivitySchedule(
            intervalStart: DateComponents(hour: 0, minute: 0),
            intervalEnd: DateComponents(hour: 23, minute: 59),
            repeats: true
        )

        // Set up threshold: alert after 20 minutes continuous use
        let threshold = DeviceActivityEvent.Threshold(
            timeInterval: 20 * 60 // 20 minutes
        )

        var events: [DeviceActivityEvent.Name: DeviceActivityEvent] = [:]

        for appToken in selectedApps.applicationTokens {
            let eventName = DeviceActivityEvent.Name("threshold_\(appToken.hashValue)")
            events[eventName] = DeviceActivityEvent(
                applications: [appToken],
                threshold: threshold
            )
        }

        do {
            try deviceActivityCenter.startMonitoring(
                .init("mindful_daily"),
                during: schedule,
                events: events
            )
        } catch {
            print("Failed to start monitoring: \(error)")
        }
    }

    func startBedtimeMonitoring(start: DateComponents, end: DateComponents) {
        let schedule = DeviceActivitySchedule(
            intervalStart: start,
            intervalEnd: end,
            repeats: true
        )

        do {
            try deviceActivityCenter.startMonitoring(
                .init("mindful_bedtime"),
                during: schedule
            )
        } catch {
            print("Failed to start bedtime monitoring: \(error)")
        }
    }

    func stopAllMonitoring() {
        deviceActivityCenter.stopMonitoring()
        store.clearAllSettings()
    }

    // MARK: - Open Tracking

    func recordAppOpen() {
        todayOpenCount += 1
        defaults.set(todayOpenCount, forKey: "todayOpenCount_\(dateKey)")
    }

    func resetDailyCount() {
        todayOpenCount = 0
    }

    private var dateKey: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        return formatter.string(from: Date())
    }

    /// Determine friction level based on context
    func determineFrictionLevel(
        openCount: Int,
        isHighRiskWindow: Bool,
        consecutiveBypasses: Int,
        motivationScore: Int,
        isPremium: Bool
    ) -> Int {
        // Level 1: First 2 opens of the day
        if openCount <= 2 && !isHighRiskWindow {
            return 1
        }

        // Level 3: High-risk window or 2+ consecutive bypasses
        if isHighRiskWindow || consecutiveBypasses >= 2 {
            return 3
        }

        // Level 4: After CBT check-in or high motivation (Premium only)
        if isPremium && (consecutiveBypasses >= 3 || motivationScore >= 4) {
            return min(4, isPremium ? 4 : 3)
        }

        // Level 2: Default for 3rd+ open
        return 2
    }
}

// MARK: - DeviceActivity Name Extension

extension DeviceActivityName {
    init(_ name: String) {
        self.init(rawValue: name)
    }
}
