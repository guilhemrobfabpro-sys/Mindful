import Foundation

/// CBT Engine: Hybrid system with pre-authored content and algorithmic selection
final class CBTEngine {
    static let shared = CBTEngine()

    private init() {}

    // MARK: - CBT Theme Selection

    struct CBTTheme {
        let primaryTheme: Theme
        let technique: String
        let description: String

        enum Theme: String {
            case behavioralActivation = "Behavioral Activation"
            case cognitiveRestructuring = "Cognitive Restructuring"
            case mindfulnessBehavioral = "Mindfulness + Behavioral"
            case schemaWork = "Schema Work (lite)"
        }
    }

    func selectTheme(for triggerType: TriggerProfile.TriggerType) -> CBTTheme {
        switch triggerType {
        case .avoidance:
            return CBTTheme(
                primaryTheme: .behavioralActivation,
                technique: "Action scheduling, task decomposition, 5-minute rule",
                description: "We'll work on breaking the avoidance cycle with small, achievable actions."
            )
        case .anxiety:
            return CBTTheme(
                primaryTheme: .cognitiveRestructuring,
                technique: "Thought records, decatastrophizing, cognitive defusion",
                description: "We'll explore the thoughts behind your phone use and find calmer perspectives."
            )
        case .boredom:
            return CBTTheme(
                primaryTheme: .mindfulnessBehavioral,
                technique: "Urge surfing, stimulus control, alternative behavior menu",
                description: "We'll build awareness of the urge and create a menu of fulfilling alternatives."
            )
        case .social:
            return CBTTheme(
                primaryTheme: .schemaWork,
                technique: "Values clarification, social comparison reframing",
                description: "We'll examine what connection really means to you and reduce comparison habits."
            )
        }
    }

    // MARK: - Micro-CBT (Level 3 Friction)

    struct MicroCBTSession {
        let step1Options: [CBTLog.TriggerCategory]  // Identify
        let step2Prompt: String                       // Notice
        let step3Reframe: CBTReframe?                // Reframe
        let step4Options: [AlternativeAction]         // Choose
    }

    struct AlternativeAction: Identifiable {
        let id = UUID()
        let text: String
        let icon: String
        let type: ActionType

        enum ActionType {
            case scrollAnyway
            case intentionalBreak
            case alternativeActivity
            case openTaskList
        }
    }

    func createMicroCBTSession(triggerCategory: CBTLog.TriggerCategory? = nil) -> MicroCBTSession {
        let reframe = triggerCategory.flatMap { CBTReframe.reframe(for: $0) }

        return MicroCBTSession(
            step1Options: CBTLog.TriggerCategory.allCases,
            step2Prompt: "What thought came just before you reached for your phone?",
            step3Reframe: reframe,
            step4Options: [
                AlternativeAction(text: "Scroll anyway", icon: "arrow.down.circle", type: .scrollAnyway),
                AlternativeAction(text: "Take a 5-min intentional break", icon: "pause.circle", type: .intentionalBreak),
                AlternativeAction(text: "Do an alternative activity", icon: "figure.walk", type: .alternativeActivity),
                AlternativeAction(text: "Open my task list", icon: "checklist", type: .openTaskList)
            ]
        )
    }

    // MARK: - Weekly CBT Program

    struct WeeklyExercise: Identifiable {
        let id: String
        let weekNumber: Int
        let title: String
        let description: String
        let estimatedMinutes: Int
        let steps: [ExerciseStep]
    }

    struct ExerciseStep {
        let instruction: String
        let type: StepType

        enum StepType {
            case text           // Read-only instruction
            case freeText       // User writes response
            case singleChoice   // Select one option
            case multiChoice    // Select multiple
            case scale          // 1-5 or 1-10 rating
        }
    }

    /// 4-week rotating program (Premium)
    static let weeklyProgram: [WeeklyExercise] = [
        WeeklyExercise(
            id: "week1_awareness",
            weekNumber: 1,
            title: "Awareness & Triggers",
            description: "This week, we'll build awareness of what triggers your scrolling habit.",
            estimatedMinutes: 8,
            steps: [
                ExerciseStep(instruction: "Think about the last 3 times you opened a social media app. What were you doing just before?", type: .freeText),
                ExerciseStep(instruction: "Which of these were you feeling? (Select all that apply)", type: .multiChoice),
                ExerciseStep(instruction: "Rate how aware you typically are of picking up your phone (1 = Not at all, 5 = Very aware)", type: .scale),
                ExerciseStep(instruction: "This week's practice: Each time you notice an urge to scroll, pause for 3 seconds and name the feeling.", type: .text)
            ]
        ),
        WeeklyExercise(
            id: "week2_patterns",
            weekNumber: 2,
            title: "Cognitive Patterns",
            description: "Let's examine the thoughts that drive your scrolling behavior.",
            estimatedMinutes: 10,
            steps: [
                ExerciseStep(instruction: "What thought usually comes right before you start scrolling? Write the first one that comes to mind.", type: .freeText),
                ExerciseStep(instruction: "How much do you believe this thought is true? (1 = Not at all, 5 = Completely)", type: .scale),
                ExerciseStep(instruction: "If a friend told you they had this thought, what would you say to them?", type: .freeText),
                ExerciseStep(instruction: "This week's practice: When you catch the thought, try saying 'I notice I'm having the thought that...' before it.", type: .text)
            ]
        ),
        WeeklyExercise(
            id: "week3_alternatives",
            weekNumber: 3,
            title: "Behavioral Alternatives",
            description: "Time to build your personal menu of alternative activities.",
            estimatedMinutes: 7,
            steps: [
                ExerciseStep(instruction: "List 3 activities that take 5 minutes or less and make you feel good.", type: .freeText),
                ExerciseStep(instruction: "List 2 activities that take 15-30 minutes and leave you energized.", type: .freeText),
                ExerciseStep(instruction: "Which of these could you do right now, in your current environment?", type: .multiChoice),
                ExerciseStep(instruction: "This week's practice: When you feel the urge to scroll, try one of your alternatives instead.", type: .text)
            ]
        ),
        WeeklyExercise(
            id: "week4_habits",
            weekNumber: 4,
            title: "Long-Term Habits",
            description: "Let's consolidate your progress into lasting change.",
            estimatedMinutes: 8,
            steps: [
                ExerciseStep(instruction: "Reflect on the past 3 weeks. What's one thing that surprised you about your phone habits?", type: .freeText),
                ExerciseStep(instruction: "Rate your confidence in managing your screen time now vs. when you started (1 = Same, 5 = Much better)", type: .scale),
                ExerciseStep(instruction: "What's one rule or routine you want to keep going forward?", type: .freeText),
                ExerciseStep(instruction: "Your ongoing practice: Review your progress every Sunday evening for 5 minutes.", type: .text)
            ]
        )
    ]

    func getCurrentWeekExercise() -> WeeklyExercise {
        let weekOfYear = Calendar.current.component(.weekOfYear, from: Date())
        let weekIndex = (weekOfYear - 1) % 4  // Rotating 4-week cycle
        return Self.weeklyProgram[weekIndex]
    }
}
