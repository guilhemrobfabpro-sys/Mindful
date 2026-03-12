import Foundation

struct UserProfile: Codable, Identifiable {
    var id: UUID { userId }
    let userId: UUID
    var personaType: PersonaType
    var triggerProfile: TriggerProfile
    var goal: UserGoal
    var frictionLevel: FrictionLevel
    var language: String
    var motivationScore: Int // 1-5
    var barrier: Barrier

    enum PersonaType: String, Codable {
        case student
        case working
        case both
        case other
    }

    enum UserGoal: String, Codable, CaseIterable {
        case sleepBetter = "sleep_better"
        case procrastinateLess = "procrastinate_less"
        case feelLessAnxious = "feel_less_anxious"
        case moreRealLifeTime = "more_real_life_time"
        case lessDependentOnPhone = "less_dependent_on_phone"

        var displayKey: String {
            switch self {
            case .sleepBetter: return "Sleep better"
            case .procrastinateLess: return "Procrastinate less"
            case .feelLessAnxious: return "Feel less anxious"
            case .moreRealLifeTime: return "Have more real-life time"
            case .lessDependentOnPhone: return "Be less dependent on my phone"
            }
        }
    }

    enum Barrier: String, Codable, CaseIterable {
        case forget = "forget"
        case frustrated = "frustrated"
        case dontBelieve = "dont_believe"
        case firstTry = "first_try"

        var displayKey: String {
            switch self {
            case .forget: return "I forget about it"
            case .frustrated: return "I get frustrated"
            case .dontBelieve: return "I don't believe it'll work"
            case .firstTry: return "Nothing — this is my first try"
            }
        }
    }

    enum CodingKeys: String, CodingKey {
        case userId = "user_id"
        case personaType = "persona_type"
        case triggerProfile = "trigger_profile"
        case goal
        case frictionLevel = "friction_level"
        case language
        case motivationScore = "motivation_score"
        case barrier
    }
}

// MARK: - Trigger Profile

struct TriggerProfile: Codable {
    var primaryTrigger: TriggerType
    var motivations: [Motivation]
    var topApps: [MonitoredApp]
    var assessmentScores: AssessmentScores

    enum TriggerType: String, Codable {
        case anxiety
        case avoidance
        case boredom
        case social
    }

    enum Motivation: String, Codable, CaseIterable {
        case scrollTooMuch = "scroll_too_much"
        case stressedDistracted = "stressed_distracted"
        case someoneSuggested = "someone_suggested"
        case betterSleep = "better_sleep"
        case moreProductive = "more_productive"

        var displayKey: String {
            switch self {
            case .scrollTooMuch: return "I scroll too much and I know it"
            case .stressedDistracted: return "I'm stressed and distracted"
            case .someoneSuggested: return "Someone suggested it"
            case .betterSleep: return "I want better sleep"
            case .moreProductive: return "I want to be more productive"
            }
        }
    }

    enum MonitoredApp: String, Codable, CaseIterable {
        case tiktok = "tiktok"
        case instagram = "instagram"
        case youtubeShorts = "youtube_shorts"
        case snapchat = "snapchat"
        case twitterX = "twitter_x"
        case other = "other"

        var displayName: String {
            switch self {
            case .tiktok: return "TikTok"
            case .instagram: return "Instagram"
            case .youtubeShorts: return "YouTube Shorts"
            case .snapchat: return "Snapchat"
            case .twitterX: return "Twitter/X"
            case .other: return "Other"
            }
        }

        var iconName: String {
            switch self {
            case .tiktok: return "play.rectangle.fill"
            case .instagram: return "camera.fill"
            case .youtubeShorts: return "play.circle.fill"
            case .snapchat: return "message.fill"
            case .twitterX: return "bubble.left.fill"
            case .other: return "app.fill"
            }
        }
    }
}

// MARK: - Assessment

struct AssessmentScores: Codable {
    /// "I open my phone without really knowing why."
    var unknownOpen: Int // 0=Rarely, 1=Sometimes, 2=Often
    /// "I scroll to avoid something I should be doing."
    var avoidanceScroll: Int
    /// "I feel worse after a long scroll session."
    var postScrollGuilt: Int
    /// "I check my phone within 5 minutes of waking up."
    var morningCheck: Int
    /// "I lose track of time when I'm on my phone."
    var timeLost: Int
    /// "I feel anxious if I haven't checked my phone recently."
    var phoneAnxiety: Int

    /// Compute primary trigger from assessment scores
    var computedTrigger: TriggerProfile.TriggerType {
        let anxietyScore = phoneAnxiety + morningCheck
        let avoidanceScore = avoidanceScroll + postScrollGuilt
        let boredomScore = unknownOpen + timeLost

        let maxScore = max(anxietyScore, avoidanceScore, boredomScore)
        if maxScore == anxietyScore { return .anxiety }
        if maxScore == avoidanceScore { return .avoidance }
        return .boredom
    }

    /// Compute default friction level
    var computedFrictionLevel: FrictionLevel {
        let total = unknownOpen + avoidanceScroll + postScrollGuilt + morningCheck + timeLost + phoneAnxiety
        if total >= 9 { return .high }
        if total >= 5 { return .medium }
        return .low
    }
}

// MARK: - Friction Level

enum FrictionLevel: String, Codable {
    case low
    case medium
    case high

    var defaultMaxLevel: Int {
        switch self {
        case .low: return 2
        case .medium: return 3
        case .high: return 4
        }
    }
}
