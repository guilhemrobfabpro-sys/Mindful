import SwiftUI
import RevenueCat

struct PremiumUpsellView: View {
    @EnvironmentObject var subscriptionService: SubscriptionService
    @Environment(\.dismiss) private var dismiss
    @State private var selectedPackage: Package?
    @State private var isPurchasing = false
    @State private var errorMessage: String?

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: MindfulSpacing.xl) {
                    // Header
                    VStack(spacing: MindfulSpacing.md) {
                        Image(systemName: "star.circle.fill")
                            .font(.system(size: 64))
                            .foregroundStyle(Color.MindfulTheme.accent)

                        Text(L10n.Premium.title)
                            .font(MindfulFont.title())
                            .foregroundStyle(Color.MindfulTheme.darkText)

                        Text("Go deeper. Build lasting change.")
                            .font(MindfulFont.body())
                            .foregroundStyle(Color.MindfulTheme.secondaryText)
                    }
                    .padding(.top, MindfulSpacing.xl)

                    // Feature comparison
                    VStack(spacing: MindfulSpacing.md) {
                        PremiumFeatureRow(feature: "All 4 friction levels", icon: "shield.fill")
                        PremiumFeatureRow(feature: "Unlimited monitored apps", icon: "apps.iphone")
                        PremiumFeatureRow(feature: "Full 4-week CBT program", icon: "brain.head.profile")
                        PremiumFeatureRow(feature: "7+ guided meditations + offline", icon: "wind")
                        PremiumFeatureRow(feature: "7 & 30-day analytics + insights", icon: "chart.line.uptrend.xyaxis")
                        PremiumFeatureRow(feature: "3 personalized daily challenges", icon: "target")
                        PremiumFeatureRow(feature: "Streak protection", icon: "flame.fill")
                        PremiumFeatureRow(feature: "No ads", icon: "xmark.circle")
                    }
                    .padding(.horizontal, MindfulSpacing.lg)

                    // Pricing Plans
                    VStack(spacing: MindfulSpacing.md) {
                        ForEach(subscriptionService.availablePackages, id: \.identifier) { package in
                            PricingCard(
                                package: package,
                                isSelected: selectedPackage?.identifier == package.identifier
                            ) {
                                selectedPackage = package
                            }
                        }

                        // Fallback if packages haven't loaded
                        if subscriptionService.availablePackages.isEmpty {
                            PricingCardStatic(
                                title: "Monthly",
                                price: "8.99€/month",
                                isPopular: false,
                                isSelected: false
                            ) {}

                            PricingCardStatic(
                                title: "Annual",
                                price: "59.99€/year",
                                subtitle: "Save 44%",
                                isPopular: true,
                                isSelected: true
                            ) {}
                        }
                    }
                    .padding(.horizontal, MindfulSpacing.lg)

                    // CTA
                    VStack(spacing: MindfulSpacing.md) {
                        MindfulButton(
                            title: L10n.Premium.startTrial,
                            isLoading: isPurchasing
                        ) {
                            purchase()
                        }

                        Button(L10n.Premium.restorePurchases) {
                            Task {
                                try? await subscriptionService.restorePurchases()
                                if subscriptionService.isPremium {
                                    dismiss()
                                }
                            }
                        }
                        .font(MindfulFont.caption())
                        .foregroundStyle(Color.MindfulTheme.secondaryText)

                        if let error = errorMessage {
                            Text(error)
                                .font(MindfulFont.caption())
                                .foregroundStyle(Color.MindfulTheme.error)
                        }
                    }
                    .padding(.horizontal, MindfulSpacing.lg)

                    // Legal
                    Text("Payment will be charged to your Apple ID account. Subscription automatically renews unless cancelled at least 24 hours before the end of the current period.")
                        .font(MindfulFont.caption(11))
                        .foregroundStyle(Color.MindfulTheme.tertiaryText)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, MindfulSpacing.xl)

                    Spacer(minLength: MindfulSpacing.xxl)
                }
            }
            .background(Color.MindfulTheme.background)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Close") { dismiss() }
                        .foregroundStyle(Color.MindfulTheme.secondaryText)
                }
            }
            .task {
                await subscriptionService.fetchOfferings()
            }
        }
    }

    private func purchase() {
        guard let package = selectedPackage ?? subscriptionService.availablePackages.first else {
            errorMessage = "Please select a plan"
            return
        }

        isPurchasing = true
        errorMessage = nil

        Task {
            do {
                let success = try await subscriptionService.purchase(package: package)
                isPurchasing = false
                if success {
                    dismiss()
                }
            } catch {
                isPurchasing = false
                errorMessage = error.localizedDescription
            }
        }
    }
}

// MARK: - Components

struct PremiumFeatureRow: View {
    let feature: String
    let icon: String

    var body: some View {
        HStack(spacing: MindfulSpacing.md) {
            Image(systemName: icon)
                .foregroundStyle(Color.MindfulTheme.primary)
                .frame(width: 24)

            Text(feature)
                .font(MindfulFont.body())
                .foregroundStyle(Color.MindfulTheme.darkText)

            Spacer()

            Image(systemName: "checkmark")
                .foregroundStyle(Color.MindfulTheme.success)
        }
    }
}

struct PricingCard: View {
    let package: Package
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(spacing: MindfulSpacing.sm) {
                Text(package.storeProduct.localizedTitle)
                    .font(MindfulFont.bodyMedium())
                    .foregroundStyle(Color.MindfulTheme.darkText)

                Text(package.localizedPriceString)
                    .font(MindfulFont.heading())
                    .foregroundStyle(Color.MindfulTheme.primary)
            }
            .frame(maxWidth: .infinity)
            .padding(MindfulSpacing.md)
            .background(isSelected ? Color.MindfulTheme.primary.opacity(0.08) : Color.MindfulTheme.surface)
            .clipShape(RoundedRectangle(cornerRadius: MindfulRadius.lg))
            .overlay {
                RoundedRectangle(cornerRadius: MindfulRadius.lg)
                    .stroke(isSelected ? Color.MindfulTheme.primary : Color.MindfulTheme.surfaceSecondary, lineWidth: 2)
            }
        }
    }
}

struct PricingCardStatic: View {
    let title: String
    let price: String
    var subtitle: String? = nil
    var isPopular: Bool = false
    var isSelected: Bool = false
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(spacing: MindfulSpacing.sm) {
                if isPopular {
                    Text("Most Popular")
                        .font(MindfulFont.caption(11))
                        .foregroundStyle(.white)
                        .padding(.horizontal, MindfulSpacing.sm)
                        .padding(.vertical, 2)
                        .background(Color.MindfulTheme.accent)
                        .clipShape(Capsule())
                }

                Text(title)
                    .font(MindfulFont.bodyMedium())
                    .foregroundStyle(Color.MindfulTheme.darkText)

                Text(price)
                    .font(MindfulFont.heading())
                    .foregroundStyle(Color.MindfulTheme.primary)

                if let subtitle {
                    Text(subtitle)
                        .font(MindfulFont.caption())
                        .foregroundStyle(Color.MindfulTheme.success)
                }
            }
            .frame(maxWidth: .infinity)
            .padding(MindfulSpacing.md)
            .background(isSelected ? Color.MindfulTheme.primary.opacity(0.08) : Color.MindfulTheme.surface)
            .clipShape(RoundedRectangle(cornerRadius: MindfulRadius.lg))
            .overlay {
                RoundedRectangle(cornerRadius: MindfulRadius.lg)
                    .stroke(isSelected ? Color.MindfulTheme.primary : Color.MindfulTheme.surfaceSecondary, lineWidth: 2)
            }
        }
    }
}
