import Foundation

struct MeditationTrack: Codable, Identifiable {
    let id: String
    var title: String
    var localizedTitleKey: String
    var durationSeconds: Int
    var category: Category
    var triggerContext: [TriggerContext]
    var tier: Tier
    var audioURLEnglish: String?
    var audioURLFrench: String?
    var instructions: [MeditationStep]

    enum Category: String, Codable {
        case breathing
        case grounding
        case bodyScan = "body_scan"
        case urgeSurfing = "urge_surfing"
        case intention
        case studyFocus = "study_focus"
        case sleep
    }

    enum TriggerContext: String, Codable {
        case frictionLevel2 = "friction_level_2"
        case emergencyKit = "emergency_kit"
        case anxietyProfile = "anxiety_profile"
        case bedtime = "bedtime"
        case avoidanceProfile = "avoidance_profile"
        case firstOpenOfDay = "first_open"
        case examPack = "exam_pack"
    }

    enum Tier: String, Codable {
        case free
        case premium
    }

    var durationMinutes: Int {
        durationSeconds / 60
    }

    var iconName: String {
        switch category {
        case .breathing: return "wind"
        case .grounding: return "hand.raised.fill"
        case .bodyScan: return "figure.stand"
        case .urgeSurfing: return "water.waves"
        case .intention: return "sunrise.fill"
        case .studyFocus: return "book.fill"
        case .sleep: return "moon.fill"
        }
    }

    var gradientColors: [String] {
        switch category {
        case .breathing: return ["2A9D8F", "3DB8A9"]
        case .grounding: return ["6366F1", "818CF8"]
        case .bodyScan: return ["8B5CF6", "A78BFA"]
        case .urgeSurfing: return ["0EA5E9", "38BDF8"]
        case .intention: return ["F59E0B", "FCD34D"]
        case .studyFocus: return ["10B981", "34D399"]
        case .sleep: return ["4338CA", "6366F1"]
        }
    }
}

struct MeditationStep: Codable {
    let instruction: String
    let durationSeconds: Int
    let breathPhase: BreathPhase?

    enum BreathPhase: String, Codable {
        case inhale
        case hold
        case exhale
        case pause
    }
}

// MARK: - MVP Meditation Library

extension MeditationTrack {
    static let mvpLibrary: [MeditationTrack] = [
        MeditationTrack(
            id: "anchor_breathing",
            title: "Anchor Breathing (4-7-8)",
            localizedTitleKey: "meditation.anchorBreathing",
            durationSeconds: 120,
            category: .breathing,
            triggerContext: [.frictionLevel2, .emergencyKit],
            tier: .free,
            instructions: MeditationTrack.breathingSteps478()
        ),
        MeditationTrack(
            id: "grounding_54321",
            title: "5-4-3-2-1 Grounding",
            localizedTitleKey: "meditation.grounding",
            durationSeconds: 180,
            category: .grounding,
            triggerContext: [.anxietyProfile, .emergencyKit],
            tier: .free,
            instructions: [
                MeditationStep(instruction: "Find 5 things you can see around you", durationSeconds: 30, breathPhase: nil),
                MeditationStep(instruction: "Notice 4 things you can touch", durationSeconds: 30, breathPhase: nil),
                MeditationStep(instruction: "Listen for 3 sounds", durationSeconds: 30, breathPhase: nil),
                MeditationStep(instruction: "Identify 2 things you can smell", durationSeconds: 30, breathPhase: nil),
                MeditationStep(instruction: "Notice 1 thing you can taste", durationSeconds: 30, breathPhase: nil),
                MeditationStep(instruction: "Take a deep breath. You are here.", durationSeconds: 30, breathPhase: .inhale)
            ]
        ),
        MeditationTrack(
            id: "body_scan_short",
            title: "Body Scan (Short)",
            localizedTitleKey: "meditation.bodyScan",
            durationSeconds: 300,
            category: .bodyScan,
            triggerContext: [.bedtime],
            tier: .free,
            instructions: [
                MeditationStep(instruction: "Close your eyes. Take three deep breaths.", durationSeconds: 30, breathPhase: .inhale),
                MeditationStep(instruction: "Notice any tension in your forehead and jaw. Let it soften.", durationSeconds: 45, breathPhase: nil),
                MeditationStep(instruction: "Bring attention to your shoulders. Let them drop.", durationSeconds: 45, breathPhase: nil),
                MeditationStep(instruction: "Feel your hands. Notice any tingling or warmth.", durationSeconds: 45, breathPhase: nil),
                MeditationStep(instruction: "Scan down to your stomach. Breathe into any tightness.", durationSeconds: 45, breathPhase: .inhale),
                MeditationStep(instruction: "Notice your legs and feet on the ground.", durationSeconds: 45, breathPhase: nil),
                MeditationStep(instruction: "Take a full breath. Your whole body is present.", durationSeconds: 45, breathPhase: .exhale)
            ]
        ),
        MeditationTrack(
            id: "urge_surfing",
            title: "Urge Surfing",
            localizedTitleKey: "meditation.urgeSurfing",
            durationSeconds: 240,
            category: .urgeSurfing,
            triggerContext: [.avoidanceProfile],
            tier: .free,
            instructions: [
                MeditationStep(instruction: "Notice the urge to scroll. Where do you feel it in your body?", durationSeconds: 40, breathPhase: nil),
                MeditationStep(instruction: "Imagine the urge as a wave. It rises, peaks, and falls.", durationSeconds: 40, breathPhase: nil),
                MeditationStep(instruction: "Breathe in slowly. Don't fight the wave — ride it.", durationSeconds: 40, breathPhase: .inhale),
                MeditationStep(instruction: "The urge is still here, but it's smaller now.", durationSeconds: 40, breathPhase: nil),
                MeditationStep(instruction: "Breathe out. The wave is passing.", durationSeconds: 40, breathPhase: .exhale),
                MeditationStep(instruction: "You chose to stay. That's strength.", durationSeconds: 40, breathPhase: nil)
            ]
        ),
        MeditationTrack(
            id: "morning_intention",
            title: "Morning Intention",
            localizedTitleKey: "meditation.morningIntention",
            durationSeconds: 120,
            category: .intention,
            triggerContext: [.firstOpenOfDay],
            tier: .premium,
            instructions: [
                MeditationStep(instruction: "Good morning. Before you start scrolling, take a moment.", durationSeconds: 20, breathPhase: nil),
                MeditationStep(instruction: "Take a deep breath in.", durationSeconds: 20, breathPhase: .inhale),
                MeditationStep(instruction: "Set one intention for today. What matters most?", durationSeconds: 40, breathPhase: nil),
                MeditationStep(instruction: "Breathe out. Carry this intention with you.", durationSeconds: 20, breathPhase: .exhale),
                MeditationStep(instruction: "You're ready. Make today count.", durationSeconds: 20, breathPhase: nil)
            ]
        ),
        MeditationTrack(
            id: "study_reset",
            title: "Study Reset",
            localizedTitleKey: "meditation.studyReset",
            durationSeconds: 180,
            category: .studyFocus,
            triggerContext: [.examPack],
            tier: .premium,
            instructions: [
                MeditationStep(instruction: "You were about to scroll. Instead, let's reset.", durationSeconds: 30, breathPhase: nil),
                MeditationStep(instruction: "Breathe in for 4 counts.", durationSeconds: 30, breathPhase: .inhale),
                MeditationStep(instruction: "Hold for 4 counts.", durationSeconds: 30, breathPhase: .hold),
                MeditationStep(instruction: "Breathe out for 4 counts.", durationSeconds: 30, breathPhase: .exhale),
                MeditationStep(instruction: "What's the one thing you need to focus on right now?", durationSeconds: 30, breathPhase: nil),
                MeditationStep(instruction: "Go. You've got this.", durationSeconds: 30, breathPhase: nil)
            ]
        ),
        MeditationTrack(
            id: "sleep_wind_down",
            title: "Sleep Wind-Down",
            localizedTitleKey: "meditation.sleepWindDown",
            durationSeconds: 480,
            category: .sleep,
            triggerContext: [.bedtime],
            tier: .premium,
            instructions: [
                MeditationStep(instruction: "It's time to let the day go. Close your eyes.", durationSeconds: 60, breathPhase: nil),
                MeditationStep(instruction: "Breathe in slowly... 4... 3... 2... 1.", durationSeconds: 60, breathPhase: .inhale),
                MeditationStep(instruction: "Hold gently... 7... 6... 5... 4... 3... 2... 1.", durationSeconds: 60, breathPhase: .hold),
                MeditationStep(instruction: "Exhale completely... 8... 7... 6... 5... 4... 3... 2... 1.", durationSeconds: 60, breathPhase: .exhale),
                MeditationStep(instruction: "Let your thoughts pass like clouds. You don't need to follow them.", durationSeconds: 60, breathPhase: nil),
                MeditationStep(instruction: "Your body is heavy. Your mind is quiet.", durationSeconds: 60, breathPhase: nil),
                MeditationStep(instruction: "Breathe naturally. Let sleep come.", durationSeconds: 60, breathPhase: nil),
                MeditationStep(instruction: "Goodnight.", durationSeconds: 60, breathPhase: nil)
            ]
        )
    ]

    static func breathingSteps478() -> [MeditationStep] {
        var steps: [MeditationStep] = []
        // 6 cycles of 4-7-8 = ~114 seconds + intro/outro
        steps.append(MeditationStep(instruction: "Find a comfortable position. Let's begin.", durationSeconds: 6, breathPhase: nil))
        for _ in 0..<6 {
            steps.append(MeditationStep(instruction: "Breathe in", durationSeconds: 4, breathPhase: .inhale))
            steps.append(MeditationStep(instruction: "Hold", durationSeconds: 7, breathPhase: .hold))
            steps.append(MeditationStep(instruction: "Breathe out", durationSeconds: 8, breathPhase: .exhale))
        }
        return steps
    }
}
