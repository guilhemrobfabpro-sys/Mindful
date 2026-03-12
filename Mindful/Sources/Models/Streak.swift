import Foundation

struct UserStreak: Codable {
    let userId: UUID
    var currentStreak: Int
    var longestStreak: Int
    var lastActiveDate: Date?
    var totalMinutesReclaimed: Int
    var streakProtectionUsedThisWeek: Bool

    enum CodingKeys: String, CodingKey {
        case userId = "user_id"
        case currentStreak = "current_streak"
        case longestStreak = "longest_streak"
        case lastActiveDate = "last_active_date"
        case totalMinutesReclaimed = "total_minutes_reclaimed"
        case streakProtectionUsedThisWeek = "streak_protection_used"
    }

    var isActiveToday: Bool {
        guard let lastActive = lastActiveDate else { return false }
        return Calendar.current.isDateInToday(lastActive)
    }

    var wasActiveYesterday: Bool {
        guard let lastActive = lastActiveDate else { return false }
        return Calendar.current.isDateInYesterday(lastActive)
    }

    mutating func recordActivity(minutesReclaimed: Int = 0) {
        let today = Date()

        if !isActiveToday {
            if wasActiveYesterday {
                currentStreak += 1
            } else {
                currentStreak = 1
            }
        }

        longestStreak = max(longestStreak, currentStreak)
        lastActiveDate = today
        totalMinutesReclaimed += minutesReclaimed
    }

    /// Milestone thresholds for celebrations
    var currentMilestone: Int? {
        let milestones = [3, 7, 14, 30, 60, 100, 365]
        return milestones.first { $0 == currentStreak }
    }

    /// Time reclaimed formatted as real-world equivalent
    var reclaimedEquivalent: String {
        let hours = totalMinutesReclaimed / 60
        if hours >= 24 {
            let days = hours / 24
            return "\(days) full day\(days == 1 ? "" : "s")"
        } else if hours >= 8 {
            return "a full workday"
        } else if hours >= 1 {
            return "\(hours) hour\(hours == 1 ? "" : "s")"
        }
        return "\(totalMinutesReclaimed) minutes"
    }
}
