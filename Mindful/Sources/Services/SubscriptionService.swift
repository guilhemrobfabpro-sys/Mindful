import Foundation
import RevenueCat

@MainActor
final class SubscriptionService: ObservableObject {
    static let shared = SubscriptionService()

    @Published var isPremium = false
    @Published var currentPlan: UserSubscription.Plan = .free
    @Published var availablePackages: [Package] = []
    @Published var isLoading = false

    // IMPORTANT: Replace with your actual RevenueCat API key
    private static let apiKey = "YOUR_REVENUECAT_API_KEY"

    private init() {}

    // MARK: - Configuration

    func configure() {
        Purchases.logLevel = .debug
        Purchases.configure(withAPIKey: Self.apiKey)
    }

    func identify(userId: String) async {
        do {
            let (customerInfo, _) = try await Purchases.shared.logIn(userId)
            updateSubscriptionStatus(from: customerInfo)
        } catch {
            print("RevenueCat identify error: \(error)")
        }
    }

    // MARK: - Fetch Offerings

    func fetchOfferings() async {
        isLoading = true
        defer { isLoading = false }

        do {
            let offerings = try await Purchases.shared.offerings()
            if let current = offerings.current {
                availablePackages = current.availablePackages
            }
        } catch {
            print("Failed to fetch offerings: \(error)")
        }
    }

    // MARK: - Purchase

    func purchase(package: Package) async throws -> Bool {
        isLoading = true
        defer { isLoading = false }

        let result = try await Purchases.shared.purchase(package: package)

        if !result.userCancelled {
            updateSubscriptionStatus(from: result.customerInfo)
            return true
        }
        return false
    }

    // MARK: - Restore

    func restorePurchases() async throws {
        isLoading = true
        defer { isLoading = false }

        let customerInfo = try await Purchases.shared.restorePurchases()
        updateSubscriptionStatus(from: customerInfo)
    }

    // MARK: - Check Status

    func checkSubscriptionStatus() async {
        do {
            let customerInfo = try await Purchases.shared.customerInfo()
            updateSubscriptionStatus(from: customerInfo)
        } catch {
            print("Failed to check subscription: \(error)")
        }
    }

    private func updateSubscriptionStatus(from customerInfo: CustomerInfo) {
        let entitlements = customerInfo.entitlements

        if entitlements["premium"]?.isActive == true {
            isPremium = true
            // Determine specific plan from product identifier
            if let activeSubscription = customerInfo.activeSubscriptions.first {
                switch activeSubscription {
                case let id where id.contains("family"):
                    currentPlan = id.contains("annual") ? .familyAnnual : .familyMonthly
                case let id where id.contains("edu"):
                    currentPlan = .premiumEduAnnual
                case let id where id.contains("annual"):
                    currentPlan = .premiumAnnual
                default:
                    currentPlan = .premiumMonthly
                }
            }
        } else {
            isPremium = false
            currentPlan = .free
        }
    }

    // MARK: - Premium Feature Gate

    var canAccessLevel4Friction: Bool { isPremium }
    var canAccessFullCBTProgram: Bool { isPremium }
    var canAccessAllMeditations: Bool { isPremium }
    var canAccessWeeklyReport: Bool { isPremium }
    var canAccessStreakProtection: Bool { isPremium }
    var canAccessParentDashboard: Bool { currentPlan.isFamily }
    var canAccessOfflineMode: Bool { isPremium }
    var canAccessPatternInsights: Bool { isPremium }
    var canMonitorUnlimitedApps: Bool { isPremium }
    var maxMonitoredApps: Int { isPremium ? .max : 3 }
}
