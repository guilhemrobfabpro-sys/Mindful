import Foundation

struct CBTLog: Codable, Identifiable {
    let id: UUID
    let userId: UUID
    var sessionId: UUID?
    var exerciseType: ExerciseType
    var thoughtIdentified: String?
    var reframeText: String?
    var completedAt: Date
    var triggerCategory: TriggerCategory?

    enum ExerciseType: String, Codable {
        case microCBT = "micro_cbt"           // In-friction Level 3
        case weeklyExercise = "weekly"        // Weekly structured
        case behavioralActivation = "behavioral_activation"
        case cognitiveRestructuring = "cognitive_restructuring"
        case mindfulnessBehavioral = "mindfulness_behavioral"
        case schemaWork = "schema_work"
    }

    enum TriggerCategory: String, Codable, CaseIterable {
        case bored = "bored"
        case stressed = "stressed"
        case procrastinating = "procrastinating"
        case lonely = "lonely"
        case habit = "habit"

        var displayKey: String {
            switch self {
            case .bored: return "I'm bored"
            case .stressed: return "I'm stressed"
            case .procrastinating: return "I'm procrastinating"
            case .lonely: return "I'm lonely"
            case .habit: return "I'm just in the habit"
            }
        }

        var iconName: String {
            switch self {
            case .bored: return "cloud.fill"
            case .stressed: return "bolt.fill"
            case .procrastinating: return "clock.arrow.circlepath"
            case .lonely: return "person.fill.questionmark"
            case .habit: return "arrow.triangle.2.circlepath"
            }
        }
    }

    enum CodingKeys: String, CodingKey {
        case id
        case userId = "user_id"
        case sessionId = "session_id"
        case exerciseType = "exercise_type"
        case thoughtIdentified = "thought_identified"
        case reframeText = "reframe_text"
        case completedAt = "completed_at"
        case triggerCategory = "trigger_category"
    }
}

// MARK: - CBT Reframes (Pre-authored content)

struct CBTReframe: Codable, Identifiable {
    let id: String
    let triggerCategory: CBTLog.TriggerCategory
    let automaticThought: String
    let reframe: String
    let alternativeActions: [String]
}

extension CBTReframe {
    static let library: [CBTReframe] = [
        CBTReframe(
            id: "bored_1",
            triggerCategory: .bored,
            automaticThought: "There's nothing else to do",
            reframe: "Boredom is a signal, not a sentence. It often means your mind is ready for something meaningful.",
            alternativeActions: ["Take a 5-minute walk", "Read a page of a book", "Stretch for 3 minutes", "Text a friend"]
        ),
        CBTReframe(
            id: "stressed_1",
            triggerCategory: .stressed,
            automaticThought: "I need to check my phone to relax",
            reframe: "Scrolling feels like relief, but it usually adds to mental noise. True rest comes from pausing, not consuming.",
            alternativeActions: ["Do a 2-minute breathing exercise", "Write down what's stressing you", "Step outside for fresh air", "Make a warm drink"]
        ),
        CBTReframe(
            id: "procrastinating_1",
            triggerCategory: .procrastinating,
            automaticThought: "I'll start after this one scroll",
            reframe: "The urge to delay is normal. Starting for just 5 minutes is enough to break the avoidance cycle.",
            alternativeActions: ["Set a 5-minute timer and start your task", "Break the task into one tiny step", "Write a to-do list", "Tell someone what you're going to do"]
        ),
        CBTReframe(
            id: "lonely_1",
            triggerCategory: .lonely,
            automaticThought: "Seeing what others are doing will make me feel connected",
            reframe: "Passive scrolling often deepens loneliness. Real connection comes from reaching out, not watching from a distance.",
            alternativeActions: ["Call or text someone you care about", "Write a message to a friend", "Go to a public space", "Join an online community actively"]
        ),
        CBTReframe(
            id: "habit_1",
            triggerCategory: .habit,
            automaticThought: "I always check my phone at this time",
            reframe: "Habits feel automatic, but they're not permanent. Noticing the pattern is the first step to changing it.",
            alternativeActions: ["Put your phone in another room for 10 minutes", "Replace with a 2-minute meditation", "Do 10 push-ups", "Drink a glass of water"]
        )
    ]

    static func reframe(for category: CBTLog.TriggerCategory) -> CBTReframe? {
        library.first { $0.triggerCategory == category }
    }
}
