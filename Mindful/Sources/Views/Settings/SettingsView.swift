import SwiftUI
import FamilyControls

struct SettingsView: View {
    @EnvironmentObject var appState: AppState
    @EnvironmentObject var authService: AuthService
    @EnvironmentObject var subscriptionService: SubscriptionService
    @EnvironmentObject var notificationService: NotificationService

    @State private var showPremium = false
    @State private var showFamilyActivityPicker = false
    @State private var showDeleteConfirmation = false
    @State private var showSignOutConfirmation = false

    var body: some View {
        NavigationStack {
            List {
                // Account Section
                Section(L10n.Settings.account) {
                    if let email = authService.currentUserId?.uuidString.prefix(8) {
                        HStack {
                            Image(systemName: "person.circle.fill")
                                .font(.title2)
                                .foregroundStyle(Color.MindfulTheme.primary)
                            VStack(alignment: .leading) {
                                Text("User")
                                    .font(MindfulFont.bodyMedium())
                                Text("ID: \(email)...")
                                    .font(MindfulFont.caption())
                                    .foregroundStyle(Color.MindfulTheme.secondaryText)
                            }
                        }
                    }
                }

                // Subscription Section
                Section(L10n.Settings.subscription) {
                    HStack {
                        Text("Current Plan")
                        Spacer()
                        Text(subscriptionService.currentPlan.rawValue.replacingOccurrences(of: "_", with: " ").capitalized)
                            .foregroundStyle(Color.MindfulTheme.secondaryText)
                    }

                    if !subscriptionService.isPremium {
                        Button {
                            showPremium = true
                        } label: {
                            Label("Upgrade to Premium", systemImage: "star.fill")
                                .foregroundStyle(Color.MindfulTheme.accent)
                        }
                    }

                    Button(L10n.Premium.restorePurchases) {
                        Task {
                            try? await subscriptionService.restorePurchases()
                        }
                    }
                }

                // Monitored Apps
                Section(L10n.Settings.appSelection) {
                    Button {
                        showFamilyActivityPicker = true
                    } label: {
                        Label("Select Apps", systemImage: "apps.iphone")
                    }

                    if !subscriptionService.canMonitorUnlimitedApps {
                        HStack {
                            Image(systemName: "info.circle")
                                .foregroundStyle(Color.MindfulTheme.secondaryText)
                            Text("Free plan: up to 3 apps")
                                .font(MindfulFont.caption())
                                .foregroundStyle(Color.MindfulTheme.secondaryText)
                        }
                    }
                }

                // Notifications
                Section(L10n.Settings.notifications) {
                    Toggle("Morning Challenge", isOn: Binding(
                        get: { true },
                        set: { _ in notificationService.scheduleRecurringNotifications() }
                    ))

                    Toggle("Streak Reminder", isOn: Binding(
                        get: { notificationService.streakReminderEnabled },
                        set: { notificationService.streakReminderEnabled = $0 }
                    ))

                    Toggle("Milestone Celebrations", isOn: Binding(
                        get: { notificationService.milestoneNotificationsEnabled },
                        set: { notificationService.milestoneNotificationsEnabled = $0 }
                    ))

                    HStack {
                        Text("Recap Time")
                        Spacer()
                        Text("\(notificationService.recapHour):00")
                            .foregroundStyle(Color.MindfulTheme.secondaryText)
                    }
                }

                // Data & Privacy
                Section(L10n.Settings.privacy) {
                    NavigationLink {
                        PrivacySettingsView()
                    } label: {
                        Label("Privacy Settings", systemImage: "hand.raised.fill")
                    }

                    Button(role: .destructive) {
                        showDeleteConfirmation = true
                    } label: {
                        Label(L10n.Settings.deleteAccount, systemImage: "trash")
                            .foregroundStyle(Color.MindfulTheme.error)
                    }
                }

                // About
                Section(L10n.Settings.about) {
                    HStack {
                        Text("Version")
                        Spacer()
                        Text("1.0.0")
                            .foregroundStyle(Color.MindfulTheme.secondaryText)
                    }

                    HStack {
                        Text("Disclaimer")
                        Spacer()
                    }

                    Text("Mindful is a wellness tool, not a substitute for professional mental health care.")
                        .font(MindfulFont.caption())
                        .foregroundStyle(Color.MindfulTheme.tertiaryText)
                }

                // Sign Out
                Section {
                    Button(role: .destructive) {
                        showSignOutConfirmation = true
                    } label: {
                        Label(L10n.Settings.signOut, systemImage: "rectangle.portrait.and.arrow.right")
                    }
                }
            }
            .navigationTitle(L10n.Settings.title)
            .tint(Color.MindfulTheme.primary)
            .familyActivityPicker(
                isPresented: $showFamilyActivityPicker,
                selection: Binding(
                    get: { ScreenTimeService.shared.selectedApps },
                    set: { ScreenTimeService.shared.saveSelection($0) }
                )
            )
            .sheet(isPresented: $showPremium) {
                PremiumUpsellView()
            }
            .alert("Sign Out", isPresented: $showSignOutConfirmation) {
                Button("Cancel", role: .cancel) {}
                Button("Sign Out", role: .destructive) {
                    Task {
                        await authService.signOut()
                        appState.signOut()
                    }
                }
            } message: {
                Text("Are you sure you want to sign out?")
            }
            .alert("Delete Account", isPresented: $showDeleteConfirmation) {
                Button("Cancel", role: .cancel) {}
                Button("Delete", role: .destructive) {
                    Task {
                        try? await authService.deleteAccount()
                        appState.signOut()
                    }
                }
            } message: {
                Text("This will permanently delete your account and all data. This cannot be undone.")
            }
        }
    }
}

// MARK: - Privacy Settings

struct PrivacySettingsView: View {
    var body: some View {
        List {
            Section("Your Data") {
                Button("Export My Data (JSON)") {
                    // TODO: Trigger data export
                }

                Button(role: .destructive) {
                    // TODO: Account deletion flow
                } label: {
                    Text("Delete All My Data")
                }
            }

            Section("Information") {
                Text("All your data is stored in the EU (Frankfurt) and is GDPR-compliant.")
                    .font(MindfulFont.caption())
                    .foregroundStyle(Color.MindfulTheme.secondaryText)

                Text("App tokens for monitored apps are never sent to our servers. They remain on your device only.")
                    .font(MindfulFont.caption())
                    .foregroundStyle(Color.MindfulTheme.secondaryText)

                Text("Session logs are retained for 12 months, then automatically deleted.")
                    .font(MindfulFont.caption())
                    .foregroundStyle(Color.MindfulTheme.secondaryText)
            }
        }
        .navigationTitle("Data & Privacy")
    }
}
