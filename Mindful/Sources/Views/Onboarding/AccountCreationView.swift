import SwiftUI
import AuthenticationServices

struct AccountCreationView: View {
    @ObservedObject var viewModel: OnboardingViewModel
    @EnvironmentObject var authService: AuthService

    var body: some View {
        ScrollView {
            VStack(spacing: MindfulSpacing.lg) {
                // Header
                VStack(spacing: MindfulSpacing.sm) {
                    Text(L10n.Onboarding.Account.title)
                        .font(MindfulFont.title())
                        .foregroundStyle(Color.MindfulTheme.darkText)
                }
                .padding(.top, MindfulSpacing.xl)

                // Social Auth
                VStack(spacing: MindfulSpacing.md) {
                    // Apple Sign In
                    SignInWithAppleButton(.continue) { request in
                        request.requestedScopes = [.email, .fullName]
                    } onCompletion: { result in
                        handleAppleSignIn(result)
                    }
                    .signInWithAppleButtonStyle(.black)
                    .frame(height: 52)
                    .clipShape(RoundedRectangle(cornerRadius: MindfulRadius.md))

                    // Google Sign In
                    MindfulButton(title: L10n.Onboarding.Account.continueGoogle, style: .outline) {
                        Task {
                            try? await authService.signInWithGoogle()
                            if authService.isAuthenticated {
                                viewModel.nextStep()
                            }
                        }
                    }
                }

                // Divider
                HStack {
                    Rectangle()
                        .fill(Color.MindfulTheme.surfaceSecondary)
                        .frame(height: 1)
                    Text("or")
                        .font(MindfulFont.caption())
                        .foregroundStyle(Color.MindfulTheme.tertiaryText)
                    Rectangle()
                        .fill(Color.MindfulTheme.surfaceSecondary)
                        .frame(height: 1)
                }

                // Email/Password
                VStack(spacing: MindfulSpacing.md) {
                    VStack(alignment: .leading, spacing: MindfulSpacing.xs) {
                        Text(L10n.Onboarding.Account.email)
                            .font(MindfulFont.label())
                            .foregroundStyle(Color.MindfulTheme.secondaryText)
                        TextField("", text: $viewModel.email)
                            .textFieldStyle(MindfulTextFieldStyle())
                            .keyboardType(.emailAddress)
                            .textContentType(.emailAddress)
                            .autocorrectionDisabled()
                            .textInputAutocapitalization(.never)
                    }

                    VStack(alignment: .leading, spacing: MindfulSpacing.xs) {
                        Text(L10n.Onboarding.Account.password)
                            .font(MindfulFont.label())
                            .foregroundStyle(Color.MindfulTheme.secondaryText)
                        SecureField("", text: $viewModel.password)
                            .textFieldStyle(MindfulTextFieldStyle())
                            .textContentType(.newPassword)
                    }
                }

                // Age Confirmation (Individual mode only)
                if viewModel.selectedMode == .individual {
                    Toggle(isOn: $viewModel.ageConfirmed) {
                        Text(L10n.Onboarding.ageConfirmation)
                            .font(MindfulFont.caption())
                            .foregroundStyle(Color.MindfulTheme.secondaryText)
                    }
                    .tint(Color.MindfulTheme.primary)
                }

                // Terms
                Toggle(isOn: $viewModel.termsAccepted) {
                    Text(L10n.Onboarding.Account.termsAgree)
                        .font(MindfulFont.caption())
                        .foregroundStyle(Color.MindfulTheme.secondaryText)
                }
                .tint(Color.MindfulTheme.primary)

                // Disclaimer
                Text(L10n.Onboarding.Account.disclaimer)
                    .font(MindfulFont.caption(12))
                    .foregroundStyle(Color.MindfulTheme.tertiaryText)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal)

                // Error
                if let error = viewModel.authError {
                    Text(error)
                        .font(MindfulFont.caption())
                        .foregroundStyle(Color.MindfulTheme.error)
                }

                // Continue Button
                MindfulButton(
                    title: L10n.Onboarding.Account.continueEmail,
                    isLoading: viewModel.isAuthLoading,
                    isDisabled: !viewModel.canProceedFromAccount || (viewModel.selectedMode == .individual && !viewModel.ageConfirmed)
                ) {
                    signUpWithEmail()
                }

                Spacer(minLength: MindfulSpacing.xl)
            }
            .padding(.horizontal, MindfulSpacing.lg)
        }
    }

    private func signUpWithEmail() {
        viewModel.isAuthLoading = true
        viewModel.authError = nil

        Task {
            do {
                try await authService.signUpWithEmail(
                    email: viewModel.email,
                    password: viewModel.password
                )
                viewModel.isAuthLoading = false
                viewModel.nextStep()
            } catch {
                viewModel.isAuthLoading = false
                viewModel.authError = error.localizedDescription
            }
        }
    }

    private func handleAppleSignIn(_ result: Result<ASAuthorization, Error>) {
        switch result {
        case .success(let auth):
            if let credential = auth.credential as? ASAuthorizationAppleIDCredential {
                Task {
                    try? await authService.signInWithApple(credential: credential)
                    if authService.isAuthenticated {
                        viewModel.nextStep()
                    }
                }
            }
        case .failure(let error):
            viewModel.authError = error.localizedDescription
        }
    }
}

// MARK: - Text Field Style

struct MindfulTextFieldStyle: TextFieldStyle {
    func _body(configuration: TextField<Self._Label>) -> some View {
        configuration
            .padding(.horizontal, MindfulSpacing.md)
            .padding(.vertical, 14)
            .background(Color.MindfulTheme.surfaceSecondary)
            .clipShape(RoundedRectangle(cornerRadius: MindfulRadius.md))
            .font(MindfulFont.body())
    }
}
