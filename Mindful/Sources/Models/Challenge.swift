import Foundation

struct DailyChallenge: Codable, Identifiable {
    let id: UUID
    let userId: UUID
    var date: Date
    var challengeText: String
    var challengeType: ChallengeType
    var isCompleted: Bool

    enum ChallengeType: String, Codable {
        case reduction          // Reduce time on an app
        case substitution       // Replace scroll with alternative
        case cbt                // Apply a CBT technique
        case mindfulness        // Complete a specific meditation
    }

    enum CodingKeys: String, CodingKey {
        case id
        case userId = "user_id"
        case date
        case challengeText = "challenge_text"
        case challengeType = "challenge_type"
        case isCompleted = "completed"
    }
}

// MARK: - Challenge Templates

extension DailyChallenge {
    static let freeTemplates: [String] = [
        "Reduce your most-used app by 15 minutes today",
        "Wait 10 seconds before opening any social media app",
        "Complete one breathing exercise today",
        "Put your phone in another room during one meal",
        "Don't check your phone for the first 30 minutes after waking up",
        "Replace one scroll session with a 5-minute walk",
        "Notice every time you pick up your phone — just notice"
    ]

    static func generateFreeChallenge(for userId: UUID) -> DailyChallenge {
        let template = freeTemplates.randomElement() ?? freeTemplates[0]
        return DailyChallenge(
            id: UUID(),
            userId: userId,
            date: Date(),
            challengeText: template,
            challengeType: [.reduction, .substitution, .mindfulness].randomElement()!,
            isCompleted: false
        )
    }
}
