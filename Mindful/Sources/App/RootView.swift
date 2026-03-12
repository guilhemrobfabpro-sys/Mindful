import SwiftUI

struct RootView: View {
    @EnvironmentObject var appState: AppState
    @EnvironmentObject var authService: AuthService

    var body: some View {
        Group {
            switch appState.currentScreen {
            case .splash:
                SplashView()
                    .onAppear {
                        Task {
                            await authService.restoreSession()
                            try? await Task.sleep(for: .seconds(1.5))
                            withAnimation(.easeInOut(duration: 0.5)) {
                                appState.determineInitialScreen()
                            }
                        }
                    }

            case .onboarding:
                OnboardingContainerView()
                    .transition(.opacity)

            case .main:
                MainTabView()
                    .transition(.opacity)
            }
        }
        .animation(.easeInOut(duration: 0.3), value: appState.currentScreen)
    }
}

struct SplashView: View {
    @State private var opacity: Double = 0
    @State private var scale: CGFloat = 0.8

    var body: some View {
        ZStack {
            Color.MindfulTheme.background
                .ignoresSafeArea()

            VStack(spacing: 16) {
                Image(systemName: "brain.head.profile")
                    .font(.system(size: 72))
                    .foregroundStyle(Color.MindfulTheme.primary)

                Text("Mindful")
                    .font(.system(size: 40, weight: .bold, design: .rounded))
                    .foregroundStyle(Color.MindfulTheme.darkText)

                Text(L10n.Splash.tagline)
                    .font(.subheadline)
                    .foregroundStyle(Color.MindfulTheme.secondaryText)
            }
            .scaleEffect(scale)
            .opacity(opacity)
        }
        .onAppear {
            withAnimation(.easeOut(duration: 0.8)) {
                opacity = 1
                scale = 1
            }
        }
    }
}
