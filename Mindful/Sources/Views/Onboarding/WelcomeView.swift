import SwiftUI

struct WelcomeView: View {
    @ObservedObject var viewModel: OnboardingViewModel

    var body: some View {
        VStack(spacing: 0) {
            Spacer()

            // Logo & Title
            VStack(spacing: MindfulSpacing.md) {
                Image(systemName: "brain.head.profile")
                    .font(.system(size: 80))
                    .foregroundStyle(Color.MindfulTheme.primary)
                    .symbolEffect(.pulse, isActive: true)

                Text("Mindful")
                    .font(.system(size: 44, weight: .bold, design: .rounded))
                    .foregroundStyle(Color.MindfulTheme.darkText)

                Text(L10n.Onboarding.Welcome.subtitle)
                    .font(MindfulFont.body())
                    .foregroundStyle(Color.MindfulTheme.secondaryText)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, MindfulSpacing.xl)
            }

            Spacer()

            // Mode Selection
            VStack(spacing: MindfulSpacing.md) {
                MindfulButton(title: L10n.Onboarding.getStarted) {
                    viewModel.selectedMode = .individual
                    viewModel.nextStep()
                }

                MindfulButton(title: L10n.Onboarding.setupFamily, style: .secondary) {
                    viewModel.selectedMode = .familyParent
                    viewModel.nextStep()
                }

                MindfulButton(title: L10n.Onboarding.joinFamily, style: .ghost) {
                    viewModel.selectedMode = .familyChild
                    viewModel.nextStep()
                }
            }
            .padding(.horizontal, MindfulSpacing.lg)
            .padding(.bottom, MindfulSpacing.xxl)
        }
    }
}
