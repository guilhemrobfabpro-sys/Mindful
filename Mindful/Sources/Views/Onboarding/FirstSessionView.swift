import SwiftUI

struct FirstSessionView: View {
    @ObservedObject var viewModel: OnboardingViewModel
    @EnvironmentObject var appState: AppState
    @State private var showMeditation = false
    @State private var isCompleting = false

    var body: some View {
        VStack(spacing: 0) {
            Spacer()

            // Success illustration
            VStack(spacing: MindfulSpacing.lg) {
                ZStack {
                    Circle()
                        .fill(Color.MindfulTheme.primary.opacity(0.1))
                        .frame(width: 120, height: 120)

                    Image(systemName: "checkmark.circle.fill")
                        .font(.system(size: 64))
                        .foregroundStyle(Color.MindfulTheme.primary)
                }

                Text(L10n.Onboarding.FirstSession.title)
                    .font(MindfulFont.title())
                    .foregroundStyle(Color.MindfulTheme.darkText)

                Text(L10n.Onboarding.FirstSession.subtitle)
                    .font(MindfulFont.body())
                    .foregroundStyle(Color.MindfulTheme.secondaryText)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, MindfulSpacing.xl)
            }

            Spacer()

            // Profile Summary Card
            ProfileSummaryCard(viewModel: viewModel)
                .padding(.horizontal, MindfulSpacing.lg)

            Spacer()

            // Actions
            VStack(spacing: MindfulSpacing.md) {
                MindfulButton(title: L10n.Onboarding.FirstSession.startMeditation) {
                    showMeditation = true
                }

                MindfulButton(
                    title: L10n.Onboarding.done,
                    style: .secondary,
                    isLoading: isCompleting
                ) {
                    completeOnboarding()
                }
            }
            .padding(.horizontal, MindfulSpacing.lg)
            .padding(.bottom, MindfulSpacing.xxl)
        }
        .sheet(isPresented: $showMeditation) {
            MeditationPlayerView(
                track: MeditationTrack.mvpLibrary[0], // Anchor Breathing
                onComplete: {
                    showMeditation = false
                }
            )
        }
    }

    private func completeOnboarding() {
        isCompleting = true
        Task {
            await viewModel.completeOnboarding()
            appState.setAppMode(
                viewModel.selectedMode == .familyParent ? .familyParent :
                viewModel.selectedMode == .familyChild ? .familyChild : .individual
            )
            appState.completeOnboarding()
            isCompleting = false
        }
    }
}

// MARK: - Profile Summary Card

struct ProfileSummaryCard: View {
    @ObservedObject var viewModel: OnboardingViewModel

    var body: some View {
        MindfulCard {
            VStack(alignment: .leading, spacing: MindfulSpacing.md) {
                Label {
                    Text("Your Profile")
                        .font(MindfulFont.bodyMedium())
                        .foregroundStyle(Color.MindfulTheme.darkText)
                } icon: {
                    Image(systemName: "person.fill")
                        .foregroundStyle(Color.MindfulTheme.primary)
                }

                HStack(spacing: MindfulSpacing.lg) {
                    ProfileStat(
                        label: "Trigger",
                        value: viewModel.computedTriggerType.rawValue.capitalized
                    )
                    ProfileStat(
                        label: "Friction",
                        value: viewModel.computedFrictionLevel.rawValue.capitalized
                    )
                    ProfileStat(
                        label: "Goal",
                        value: goalShortName
                    )
                }
            }
        }
    }

    private var goalShortName: String {
        switch viewModel.selectedGoal {
        case .sleepBetter: return "Sleep"
        case .procrastinateLess: return "Focus"
        case .feelLessAnxious: return "Calm"
        case .moreRealLifeTime: return "Life"
        case .lessDependentOnPhone: return "Free"
        }
    }
}

struct ProfileStat: View {
    let label: String
    let value: String

    var body: some View {
        VStack(spacing: 2) {
            Text(value)
                .font(MindfulFont.bodyMedium())
                .foregroundStyle(Color.MindfulTheme.primary)
            Text(label)
                .font(MindfulFont.caption(11))
                .foregroundStyle(Color.MindfulTheme.tertiaryText)
        }
    }
}
