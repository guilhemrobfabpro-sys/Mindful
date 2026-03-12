import SwiftUI

struct GoalSettingView: View {
    @ObservedObject var viewModel: OnboardingViewModel

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: MindfulSpacing.xl) {
                // Header
                Text(L10n.Onboarding.Goals.title)
                    .font(MindfulFont.title())
                    .foregroundStyle(Color.MindfulTheme.darkText)
                    .padding(.top, MindfulSpacing.lg)

                // Q7: Success in 30 days
                VStack(alignment: .leading, spacing: MindfulSpacing.md) {
                    Text(L10n.Onboarding.Goals.successQuestion)
                        .font(MindfulFont.bodyMedium())
                        .foregroundStyle(Color.MindfulTheme.darkText)

                    VStack(spacing: MindfulSpacing.sm) {
                        ForEach(UserProfile.UserGoal.allCases, id: \.self) { goal in
                            GoalOption(
                                title: goal.displayKey,
                                isSelected: viewModel.selectedGoal == goal
                            ) {
                                viewModel.selectedGoal = goal
                            }
                        }
                    }
                }

                // Q8: Motivation score (1-5 stars)
                VStack(alignment: .leading, spacing: MindfulSpacing.md) {
                    Text(L10n.Onboarding.Goals.motivationQuestion)
                        .font(MindfulFont.bodyMedium())
                        .foregroundStyle(Color.MindfulTheme.darkText)

                    VStack(spacing: MindfulSpacing.sm) {
                        HStack(spacing: MindfulSpacing.md) {
                            ForEach(1...5, id: \.self) { star in
                                Button {
                                    withAnimation(.easeInOut(duration: 0.15)) {
                                        viewModel.motivationScore = star
                                    }
                                } label: {
                                    Image(systemName: star <= viewModel.motivationScore ? "star.fill" : "star")
                                        .font(.title)
                                        .foregroundStyle(
                                            star <= viewModel.motivationScore
                                                ? Color.MindfulTheme.accent
                                                : Color.MindfulTheme.tertiaryText
                                        )
                                }
                            }
                        }
                        .frame(maxWidth: .infinity)

                        HStack {
                            Text("I'm curious")
                                .font(MindfulFont.caption())
                                .foregroundStyle(Color.MindfulTheme.tertiaryText)
                            Spacer()
                            Text("I'm determined")
                                .font(MindfulFont.caption())
                                .foregroundStyle(Color.MindfulTheme.tertiaryText)
                        }
                    }
                    .padding(MindfulSpacing.md)
                    .background(Color.MindfulTheme.surface)
                    .clipShape(RoundedRectangle(cornerRadius: MindfulRadius.md))
                    .shadow(color: Color.MindfulTheme.cardShadow, radius: 4, x: 0, y: 1)
                }

                // Q9: Barriers
                VStack(alignment: .leading, spacing: MindfulSpacing.md) {
                    Text(L10n.Onboarding.Goals.barrierQuestion)
                        .font(MindfulFont.bodyMedium())
                        .foregroundStyle(Color.MindfulTheme.darkText)

                    VStack(spacing: MindfulSpacing.sm) {
                        ForEach(UserProfile.Barrier.allCases, id: \.self) { barrier in
                            GoalOption(
                                title: barrier.displayKey,
                                isSelected: viewModel.selectedBarrier == barrier
                            ) {
                                viewModel.selectedBarrier = barrier
                            }
                        }
                    }
                }

                // Next Button
                MindfulButton(title: L10n.Onboarding.next) {
                    viewModel.nextStep()
                }

                Spacer(minLength: MindfulSpacing.xl)
            }
            .padding(.horizontal, MindfulSpacing.lg)
        }
    }
}

struct GoalOption: View {
    let title: String
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack {
                Image(systemName: isSelected ? "largecircle.fill.circle" : "circle")
                    .foregroundStyle(isSelected ? Color.MindfulTheme.primary : Color.MindfulTheme.tertiaryText)

                Text(title)
                    .font(MindfulFont.body())
                    .foregroundStyle(Color.MindfulTheme.darkText)

                Spacer()
            }
            .padding(MindfulSpacing.md)
            .background(isSelected ? Color.MindfulTheme.primary.opacity(0.05) : Color.MindfulTheme.surface)
            .clipShape(RoundedRectangle(cornerRadius: MindfulRadius.md))
            .overlay {
                RoundedRectangle(cornerRadius: MindfulRadius.md)
                    .stroke(isSelected ? Color.MindfulTheme.primary.opacity(0.3) : Color.clear, lineWidth: 1)
            }
        }
    }
}
