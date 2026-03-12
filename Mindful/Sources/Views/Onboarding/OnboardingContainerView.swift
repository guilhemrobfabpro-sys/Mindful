import SwiftUI

struct OnboardingContainerView: View {
    @EnvironmentObject var appState: AppState
    @StateObject private var viewModel = OnboardingViewModel()

    var body: some View {
        ZStack {
            Color.MindfulTheme.background
                .ignoresSafeArea()

            VStack(spacing: 0) {
                // Progress bar
                if viewModel.currentStep > 0 {
                    OnboardingProgressBar(
                        currentStep: viewModel.currentStep,
                        totalSteps: 7
                    )
                    .padding(.horizontal, MindfulSpacing.lg)
                    .padding(.top, MindfulSpacing.sm)
                }

                // Content
                TabView(selection: $viewModel.currentStep) {
                    WelcomeView(viewModel: viewModel)
                        .tag(0)

                    AccountCreationView(viewModel: viewModel)
                        .tag(1)

                    PsychographicView(viewModel: viewModel)
                        .tag(2)

                    BehavioralAssessmentView(viewModel: viewModel)
                        .tag(3)

                    GoalSettingView(viewModel: viewModel)
                        .tag(4)

                    PermissionSetupView(viewModel: viewModel)
                        .tag(5)

                    FirstSessionView(viewModel: viewModel)
                        .tag(6)
                }
                .tabViewStyle(.page(indexDisplayMode: .never))
                .animation(.easeInOut(duration: 0.3), value: viewModel.currentStep)
            }
        }
        .environmentObject(viewModel)
    }
}

// MARK: - Progress Bar

struct OnboardingProgressBar: View {
    let currentStep: Int
    let totalSteps: Int

    var body: some View {
        GeometryReader { geometry in
            ZStack(alignment: .leading) {
                RoundedRectangle(cornerRadius: 2)
                    .fill(Color.MindfulTheme.surfaceSecondary)
                    .frame(height: 4)

                RoundedRectangle(cornerRadius: 2)
                    .fill(Color.MindfulTheme.primary)
                    .frame(width: geometry.size.width * CGFloat(currentStep) / CGFloat(totalSteps), height: 4)
                    .animation(.easeInOut(duration: 0.3), value: currentStep)
            }
        }
        .frame(height: 4)
    }
}
