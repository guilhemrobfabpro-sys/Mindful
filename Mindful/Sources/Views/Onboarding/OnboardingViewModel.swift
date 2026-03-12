import SwiftUI
import FamilyControls

@MainActor
final class OnboardingViewModel: ObservableObject {
    @Published var currentStep = 0

    // Step 0: Welcome
    @Published var selectedMode: OnboardingMode = .individual
    @Published var ageConfirmed = false

    // Step 1: Account
    @Published var email = ""
    @Published var password = ""
    @Published var termsAccepted = false
    @Published var authError: String?
    @Published var isAuthLoading = false

    // Step 2: Psychographic
    @Published var situation: UserProfile.PersonaType = .student
    @Published var motivations: Set<TriggerProfile.Motivation> = []
    @Published var topApps: Set<TriggerProfile.MonitoredApp> = []

    // Step 3: Behavioral Assessment
    @Published var unknownOpen = 1     // 0=Rarely, 1=Sometimes, 2=Often
    @Published var avoidanceScroll = 1
    @Published var postScrollGuilt = 1
    @Published var morningCheck = 1
    @Published var timeLost = 1
    @Published var phoneAnxiety = 1

    // Step 4: Goals
    @Published var selectedGoal: UserProfile.UserGoal = .procrastinateLess
    @Published var motivationScore = 3  // 1-5
    @Published var selectedBarrier: UserProfile.Barrier = .firstTry

    // Step 5: Permissions
    @Published var notificationsGranted = false
    @Published var screenTimeGranted = false
    @Published var familyActivitySelection = FamilyActivitySelection()

    // Step 6: Family (if applicable)
    @Published var familyInviteCode = ""

    enum OnboardingMode {
        case individual
        case familyParent
        case familyChild
    }

    // MARK: - Navigation

    func nextStep() {
        if currentStep < 6 {
            withAnimation {
                currentStep += 1
            }
        }
    }

    func previousStep() {
        if currentStep > 0 {
            withAnimation {
                currentStep -= 1
            }
        }
    }

    // MARK: - Computed Properties

    var assessmentScores: AssessmentScores {
        AssessmentScores(
            unknownOpen: unknownOpen,
            avoidanceScroll: avoidanceScroll,
            postScrollGuilt: postScrollGuilt,
            morningCheck: morningCheck,
            timeLost: timeLost,
            phoneAnxiety: phoneAnxiety
        )
    }

    var computedTriggerType: TriggerProfile.TriggerType {
        assessmentScores.computedTrigger
    }

    var computedFrictionLevel: FrictionLevel {
        assessmentScores.computedFrictionLevel
    }

    var canProceedFromWelcome: Bool {
        selectedMode != .individual || ageConfirmed
    }

    var canProceedFromAccount: Bool {
        !email.isEmpty && password.count >= 8 && termsAccepted
    }

    var canProceedFromProfile: Bool {
        !motivations.isEmpty && !topApps.isEmpty
    }

    // MARK: - Build Profile

    func buildProfile(userId: UUID) -> UserProfile {
        let triggerProfile = TriggerProfile(
            primaryTrigger: computedTriggerType,
            motivations: Array(motivations),
            topApps: Array(topApps),
            assessmentScores: assessmentScores
        )

        return UserProfile(
            userId: userId,
            personaType: situation,
            triggerProfile: triggerProfile,
            goal: selectedGoal,
            frictionLevel: computedFrictionLevel,
            language: Locale.current.language.languageCode?.identifier ?? "en",
            motivationScore: motivationScore,
            barrier: selectedBarrier
        )
    }

    // MARK: - Complete Onboarding

    func completeOnboarding() async {
        guard let userId = AuthService.shared.currentUserId else { return }

        let profile = buildProfile(userId: userId)

        do {
            // Save profile to Supabase
            try await SupabaseService.shared.saveProfile(profile)

            // Initialize streak
            let streak = UserStreak(
                userId: userId,
                currentStreak: 0,
                longestStreak: 0,
                lastActiveDate: nil,
                totalMinutesReclaimed: 0,
                streakProtectionUsedThisWeek: false
            )
            try await SupabaseService.shared.saveStreak(streak)

            // Generate first daily challenge
            let challenge = DailyChallenge.generateFreeChallenge(for: userId)
            try await SupabaseService.shared.saveChallenge(challenge)

            // Apply Screen Time settings if authorized
            if screenTimeGranted {
                ScreenTimeService.shared.saveSelection(familyActivitySelection)
                ScreenTimeService.shared.startMonitoring()
            }

            // Schedule notifications if authorized
            if notificationsGranted {
                NotificationService.shared.scheduleRecurringNotifications()
            }

        } catch {
            print("Error completing onboarding: \(error)")
        }
    }
}
