import Foundation

struct FrictionSession: Codable, Identifiable {
    let id: UUID
    let userId: UUID
    var appTokenHash: String // Hashed app token (privacy)
    var triggeredAt: Date
    var frictionLevel: Int // 1-4
    var outcome: Outcome
    var durationSeconds: Int?

    enum Outcome: String, Codable {
        case completed
        case bypassed
        case closed
    }

    enum CodingKeys: String, CodingKey {
        case id
        case userId = "user_id"
        case appTokenHash = "app_token"
        case triggeredAt = "triggered_at"
        case frictionLevel = "friction_level"
        case outcome
        case durationSeconds = "duration_seconds"
    }
}
