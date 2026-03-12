import SwiftUI

/// Coordinates friction level display and session logging
struct FrictionCoordinatorView: View {
    @EnvironmentObject var subscriptionService: SubscriptionService
    @StateObject private var coordinator = FrictionCoordinator()
    @Environment(\.dismiss) private var dismiss

    let frictionLevel: Int

    var body: some View {
        Group {
            switch coordinator.activeLevel {
            case 1:
                NudgeOverlayView(
                    onContinue: {
                        coordinator.logOutcome(.bypassed, level: 1)
                        dismiss()
                    },
                    onDoSomethingElse: {
                        coordinator.logOutcome(.completed, level: 1)
                        dismiss()
                    }
                )

            case 2:
                BreathingPauseView(
                    onComplete: {
                        coordinator.logOutcome(.completed, level: 2)
                        dismiss()
                    },
                    onSkip: {
                        coordinator.logOutcome(.bypassed, level: 2)
                        dismiss()
                    }
                )

            case 3:
                CBTCheckInView(
                    onComplete: { trigger, thought in
                        coordinator.logCBTCompletion(trigger: trigger, thought: thought)
                        coordinator.logOutcome(.completed, level: 3)
                        dismiss()
                    },
                    onBypass: {
                        coordinator.logOutcome(.bypassed, level: 3)
                        dismiss()
                    }
                )

            case 4:
                if subscriptionService.canAccessLevel4Friction {
                    TimedPauseView(
                        onComplete: {
                            coordinator.logOutcome(.completed, level: 4)
                            dismiss()
                        },
                        onOverride: {
                            coordinator.logOutcome(.bypassed, level: 4)
                            dismiss()
                        }
                    )
                } else {
                    // Fallback to Level 3 for free users
                    CBTCheckInView(
                        onComplete: { trigger, thought in
                            coordinator.logCBTCompletion(trigger: trigger, thought: thought)
                            coordinator.logOutcome(.completed, level: 3)
                            dismiss()
                        },
                        onBypass: {
                            coordinator.logOutcome(.bypassed, level: 3)
                            dismiss()
                        }
                    )
                }

            default:
                NudgeOverlayView(
                    onContinue: { dismiss() },
                    onDoSomethingElse: { dismiss() }
                )
            }
        }
        .onAppear {
            coordinator.activeLevel = frictionLevel
        }
    }
}

// MARK: - FrictionCoordinator

@MainActor
final class FrictionCoordinator: ObservableObject {
    @Published var activeLevel: Int = 1

    func logOutcome(_ outcome: FrictionSession.Outcome, level: Int) {
        guard let userId = AuthService.shared.currentUserId else { return }

        let session = FrictionSession(
            id: UUID(),
            userId: userId,
            appTokenHash: "unknown",
            triggeredAt: Date(),
            frictionLevel: level,
            outcome: outcome,
            durationSeconds: nil
        )

        Task {
            try? await SupabaseService.shared.saveSession(session)

            // Update streak if completed
            if outcome == .completed {
                if var streak = try? await SupabaseService.shared.getStreak(userId: userId) {
                    streak.recordActivity(minutesReclaimed: estimatedMinutesReclaimed(level: level))
                    try? await SupabaseService.shared.saveStreak(streak)

                    // Check milestone
                    if let milestone = streak.currentMilestone {
                        NotificationService.shared.sendMilestoneNotification(days: milestone)
                    }
                }
            }

            // Notify parent if bypassed in family mode
            if outcome == .bypassed {
                // Parent notification handled by the DeviceActivity monitor extension
            }
        }
    }

    func logCBTCompletion(trigger: CBTLog.TriggerCategory, thought: String) {
        guard let userId = AuthService.shared.currentUserId else { return }

        let log = CBTLog(
            id: UUID(),
            userId: userId,
            sessionId: nil,
            exerciseType: .microCBT,
            thoughtIdentified: thought.isEmpty ? nil : thought,
            reframeText: CBTReframe.reframe(for: trigger)?.reframe,
            completedAt: Date(),
            triggerCategory: trigger
        )

        Task {
            try? await SupabaseService.shared.saveCBTLog(log)
        }
    }

    private func estimatedMinutesReclaimed(level: Int) -> Int {
        switch level {
        case 1: return 5
        case 2: return 10
        case 3: return 15
        case 4: return 20
        default: return 5
        }
    }
}
