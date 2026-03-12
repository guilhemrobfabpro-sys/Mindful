import Foundation

struct UserSubscription: Codable {
    let userId: UUID
    var revenueCatId: String?
    var plan: Plan
    var status: Status
    var expiresAt: Date?

    enum Plan: String, Codable {
        case free
        case premiumMonthly = "premium_monthly"
        case premiumAnnual = "premium_annual"
        case premiumEduAnnual = "premium_edu_annual"
        case familyMonthly = "family_monthly"
        case familyAnnual = "family_annual"
        case trial

        var productId: String {
            switch self {
            case .free: return ""
            case .premiumMonthly: return "com.mindful.premium.monthly"
            case .premiumAnnual: return "com.mindful.premium.annual"
            case .premiumEduAnnual: return "com.mindful.premium.edu.annual"
            case .familyMonthly: return "com.mindful.family.monthly"
            case .familyAnnual: return "com.mindful.family.annual"
            case .trial: return ""
            }
        }

        var isPremium: Bool {
            self != .free
        }

        var isFamily: Bool {
            self == .familyMonthly || self == .familyAnnual
        }
    }

    enum Status: String, Codable {
        case active
        case expired
        case cancelled
        case trial
        case none
    }

    enum CodingKeys: String, CodingKey {
        case userId = "user_id"
        case revenueCatId = "revenuecat_id"
        case plan, status
        case expiresAt = "expires_at"
    }

    var isActive: Bool {
        status == .active || status == .trial
    }

    var hasPremiumAccess: Bool {
        isActive && plan.isPremium
    }
}
