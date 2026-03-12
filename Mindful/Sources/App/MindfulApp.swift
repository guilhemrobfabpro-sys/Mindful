import SwiftUI

@main
struct MindfulApp: App {
    @StateObject private var appState = AppState()
    @StateObject private var authService = AuthService.shared
    @StateObject private var subscriptionService = SubscriptionService.shared
    @StateObject private var notificationService = NotificationService.shared

    var body: some Scene {
        WindowGroup {
            RootView()
                .environmentObject(appState)
                .environmentObject(authService)
                .environmentObject(subscriptionService)
                .environmentObject(notificationService)
                .preferredColorScheme(.light)
        }
    }
}
