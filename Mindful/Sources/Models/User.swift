import Foundation

struct MindfulUser: Codable, Identifiable {
    let id: UUID
    var email: String
    var authProvider: AuthProvider
    var mode: AppMode
    var ageConfirmed: Bool
    var createdAt: Date

    enum AuthProvider: String, Codable {
        case apple
        case google
        case email
    }

    enum CodingKeys: String, CodingKey {
        case id, email, mode
        case authProvider = "auth_provider"
        case ageConfirmed = "age_confirmed"
        case createdAt = "created_at"
    }
}
