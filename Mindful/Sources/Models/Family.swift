import Foundation

struct Family: Codable, Identifiable {
    let id: UUID
    let parentUserId: UUID
    var inviteCode: String
    var createdAt: Date

    enum CodingKeys: String, CodingKey {
        case id
        case parentUserId = "parent_user_id"
        case inviteCode = "invite_code"
        case createdAt = "created_at"
    }

    /// Generate a 6-character alphanumeric invite code
    static func generateInviteCode() -> String {
        let characters = "ABCDEFGHJKLMNPQRSTUVWXYZ23456789" // No I/O/0/1 for clarity
        return String((0..<6).map { _ in characters.randomElement()! })
    }
}

struct FamilyMember: Codable, Identifiable {
    var id: UUID { childUserId }
    let familyId: UUID
    let childUserId: UUID
    var joinedAt: Date
    var childName: String?

    enum CodingKeys: String, CodingKey {
        case familyId = "family_id"
        case childUserId = "child_user_id"
        case joinedAt = "joined_at"
        case childName = "child_name"
    }
}

// MARK: - Family Rules (Parent-configured)

struct FamilyRules: Codable {
    var frictionApps: [String] // App token identifiers
    var highRiskWindows: [TimeWindow]
    var maxFrictionLevel: Int // 1-4
    var bedtimeEnabled: Bool
    var bedtimeStart: Date
    var bedtimeEnd: Date
}

struct TimeWindow: Codable, Identifiable {
    let id: UUID
    var name: String // e.g., "Bedtime", "Study Hours"
    var startHour: Int
    var startMinute: Int
    var endHour: Int
    var endMinute: Int
    var daysOfWeek: [Int] // 1=Monday...7=Sunday

    init(id: UUID = UUID(), name: String, startHour: Int, startMinute: Int, endHour: Int, endMinute: Int, daysOfWeek: [Int]) {
        self.id = id
        self.name = name
        self.startHour = startHour
        self.startMinute = startMinute
        self.endHour = endHour
        self.endMinute = endMinute
        self.daysOfWeek = daysOfWeek
    }
}
