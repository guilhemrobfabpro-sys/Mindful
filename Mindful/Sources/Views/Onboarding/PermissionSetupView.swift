import SwiftUI
import FamilyControls

struct PermissionSetupView: View {
    @ObservedObject var viewModel: OnboardingViewModel
    @State private var showFamilyActivityPicker = false

    var body: some View {
        ScrollView {
            VStack(spacing: MindfulSpacing.xl) {
                // Header
                VStack(spacing: MindfulSpacing.sm) {
                    Text(L10n.Onboarding.Permissions.title)
                        .font(MindfulFont.title())
                        .foregroundStyle(Color.MindfulTheme.darkText)

                    Image(systemName: "shield.checkered")
                        .font(.system(size: 60))
                        .foregroundStyle(Color.MindfulTheme.primary)
                        .padding(.top, MindfulSpacing.md)
                }
                .padding(.top, MindfulSpacing.lg)

                // Notification Permission
                PermissionCard(
                    icon: "bell.badge.fill",
                    title: L10n.Onboarding.Permissions.notificationsTitle,
                    description: L10n.Onboarding.Permissions.notificationsDesc,
                    isGranted: viewModel.notificationsGranted
                ) {
                    Task {
                        viewModel.notificationsGranted = await NotificationService.shared.requestAuthorization()
                    }
                }

                // Screen Time Permission
                PermissionCard(
                    icon: "hourglass",
                    title: L10n.Onboarding.Permissions.screenTimeTitle,
                    description: L10n.Onboarding.Permissions.screenTimeDesc,
                    isGranted: viewModel.screenTimeGranted
                ) {
                    Task {
                        do {
                            try await ScreenTimeService.shared.requestAuthorization()
                            viewModel.screenTimeGranted = true
                            showFamilyActivityPicker = true
                        } catch {
                            viewModel.screenTimeGranted = false
                        }
                    }
                }

                if viewModel.screenTimeGranted {
                    // Show selected apps summary
                    VStack(alignment: .leading, spacing: MindfulSpacing.sm) {
                        HStack {
                            Image(systemName: "checkmark.circle.fill")
                                .foregroundStyle(Color.MindfulTheme.success)
                            Text("Screen Time access granted")
                                .font(MindfulFont.bodyMedium())
                                .foregroundStyle(Color.MindfulTheme.darkText)
                        }

                        Button("Select apps to monitor") {
                            showFamilyActivityPicker = true
                        }
                        .font(MindfulFont.label())
                        .foregroundStyle(Color.MindfulTheme.primary)
                    }
                    .padding(MindfulSpacing.md)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(Color.MindfulTheme.success.opacity(0.08))
                    .clipShape(RoundedRectangle(cornerRadius: MindfulRadius.md))
                }

                // Continue / Skip
                VStack(spacing: MindfulSpacing.md) {
                    MindfulButton(title: L10n.Onboarding.next) {
                        viewModel.nextStep()
                    }

                    if !viewModel.screenTimeGranted {
                        Button(L10n.Onboarding.Permissions.later) {
                            viewModel.nextStep()
                        }
                        .font(MindfulFont.label())
                        .foregroundStyle(Color.MindfulTheme.secondaryText)
                    }
                }

                Spacer(minLength: MindfulSpacing.xl)
            }
            .padding(.horizontal, MindfulSpacing.lg)
        }
        .familyActivityPicker(
            isPresented: $showFamilyActivityPicker,
            selection: $viewModel.familyActivitySelection
        )
    }
}

// MARK: - Permission Card

struct PermissionCard: View {
    let icon: String
    let title: String
    let description: String
    let isGranted: Bool
    let action: () -> Void

    var body: some View {
        VStack(spacing: MindfulSpacing.md) {
            HStack(alignment: .top, spacing: MindfulSpacing.md) {
                Image(systemName: icon)
                    .font(.title2)
                    .foregroundStyle(isGranted ? Color.MindfulTheme.success : Color.MindfulTheme.primary)
                    .frame(width: 32)

                VStack(alignment: .leading, spacing: MindfulSpacing.xs) {
                    Text(title)
                        .font(MindfulFont.bodyMedium())
                        .foregroundStyle(Color.MindfulTheme.darkText)

                    Text(description)
                        .font(MindfulFont.caption())
                        .foregroundStyle(Color.MindfulTheme.secondaryText)
                        .fixedSize(horizontal: false, vertical: true)
                }

                Spacer()
            }

            if !isGranted {
                MindfulButton(title: L10n.Onboarding.Permissions.enable, style: .secondary) {
                    action()
                }
            } else {
                HStack {
                    Image(systemName: "checkmark.circle.fill")
                        .foregroundStyle(Color.MindfulTheme.success)
                    Text("Enabled")
                        .font(MindfulFont.label())
                        .foregroundStyle(Color.MindfulTheme.success)
                }
            }
        }
        .padding(MindfulSpacing.md)
        .background(Color.MindfulTheme.surface)
        .clipShape(RoundedRectangle(cornerRadius: MindfulRadius.lg))
        .shadow(color: Color.MindfulTheme.cardShadow, radius: 6, x: 0, y: 2)
    }
}
