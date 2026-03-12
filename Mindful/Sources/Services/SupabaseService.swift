import Foundation
import Supabase

final class SupabaseService {
    static let shared = SupabaseService()

    // IMPORTANT: Replace with your actual Supabase project URL and anon key
    private static let supabaseURL = URL(string: "https://YOUR_PROJECT.supabase.co")!
    private static let supabaseAnonKey = "YOUR_ANON_KEY"

    let client: SupabaseClient

    private init() {
        client = SupabaseClient(
            supabaseURL: Self.supabaseURL,
            supabaseKey: Self.supabaseAnonKey
        )
    }

    // MARK: - Profile

    func saveProfile(_ profile: UserProfile) async throws {
        try await client
            .from("profiles")
            .upsert(profile)
            .execute()
    }

    func getProfile(userId: UUID) async throws -> UserProfile? {
        let response: [UserProfile] = try await client
            .from("profiles")
            .select()
            .eq("user_id", value: userId.uuidString)
            .execute()
            .value
        return response.first
    }

    // MARK: - Sessions

    func saveSession(_ session: FrictionSession) async throws {
        try await client
            .from("sessions")
            .insert(session)
            .execute()
    }

    func getTodaySessions(userId: UUID) async throws -> [FrictionSession] {
        let startOfDay = Calendar.current.startOfDay(for: Date())
        let response: [FrictionSession] = try await client
            .from("sessions")
            .select()
            .eq("user_id", value: userId.uuidString)
            .gte("triggered_at", value: ISO8601DateFormatter().string(from: startOfDay))
            .order("triggered_at", ascending: false)
            .execute()
            .value
        return response
    }

    // MARK: - CBT Logs

    func saveCBTLog(_ log: CBTLog) async throws {
        try await client
            .from("cbt_logs")
            .insert(log)
            .execute()
    }

    func getCBTLogs(userId: UUID, limit: Int = 20) async throws -> [CBTLog] {
        let response: [CBTLog] = try await client
            .from("cbt_logs")
            .select()
            .eq("user_id", value: userId.uuidString)
            .order("completed_at", ascending: false)
            .limit(limit)
            .execute()
            .value
        return response
    }

    // MARK: - Streaks

    func saveStreak(_ streak: UserStreak) async throws {
        try await client
            .from("streaks")
            .upsert(streak)
            .execute()
    }

    func getStreak(userId: UUID) async throws -> UserStreak? {
        let response: [UserStreak] = try await client
            .from("streaks")
            .select()
            .eq("user_id", value: userId.uuidString)
            .execute()
            .value
        return response.first
    }

    // MARK: - Challenges

    func saveChallenge(_ challenge: DailyChallenge) async throws {
        try await client
            .from("challenges")
            .upsert(challenge)
            .execute()
    }

    func getTodayChallenge(userId: UUID) async throws -> DailyChallenge? {
        let startOfDay = Calendar.current.startOfDay(for: Date())
        let response: [DailyChallenge] = try await client
            .from("challenges")
            .select()
            .eq("user_id", value: userId.uuidString)
            .gte("date", value: ISO8601DateFormatter().string(from: startOfDay))
            .limit(1)
            .execute()
            .value
        return response.first
    }

    // MARK: - Family

    func createFamily(parentUserId: UUID) async throws -> Family {
        let family = Family(
            id: UUID(),
            parentUserId: parentUserId,
            inviteCode: Family.generateInviteCode(),
            createdAt: Date()
        )
        try await client
            .from("families")
            .insert(family)
            .execute()
        return family
    }

    func joinFamily(inviteCode: String, childUserId: UUID) async throws -> Family? {
        let families: [Family] = try await client
            .from("families")
            .select()
            .eq("invite_code", value: inviteCode.uppercased())
            .execute()
            .value

        guard let family = families.first else { return nil }

        let member = FamilyMember(
            familyId: family.id,
            childUserId: childUserId,
            joinedAt: Date()
        )
        try await client
            .from("family_members")
            .insert(member)
            .execute()

        return family
    }

    func getFamilyMembers(familyId: UUID) async throws -> [FamilyMember] {
        let response: [FamilyMember] = try await client
            .from("family_members")
            .select()
            .eq("family_id", value: familyId.uuidString)
            .execute()
            .value
        return response
    }

    // MARK: - Subscription

    func saveSubscription(_ subscription: UserSubscription) async throws {
        try await client
            .from("subscriptions")
            .upsert(subscription)
            .execute()
    }

    func getSubscription(userId: UUID) async throws -> UserSubscription? {
        let response: [UserSubscription] = try await client
            .from("subscriptions")
            .select()
            .eq("user_id", value: userId.uuidString)
            .execute()
            .value
        return response.first
    }
}
