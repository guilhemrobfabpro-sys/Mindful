import SwiftUI
import Combine

enum AppMode: String, Codable {
    case individual
    case familyParent = "family_parent"
    case familyChild = "family_child"
}

enum AppScreen {
    case splash
    case onboarding
    case main
}

@MainActor
final class AppState: ObservableObject {
    @Published var currentScreen: AppScreen = .splash
    @Published var appMode: AppMode = .individual
    @Published var hasCompletedOnboarding: Bool = false
    @Published var isPremium: Bool = false
    @Published var currentLanguage: String = Locale.current.language.languageCode?.identifier ?? "en"

    private let defaults = UserDefaults(suiteName: "group.com.mindful.app") ?? .standard

    init() {
        self.hasCompletedOnboarding = defaults.bool(forKey: "hasCompletedOnboarding")
        if let modeRaw = defaults.string(forKey: "appMode"),
           let mode = AppMode(rawValue: modeRaw) {
            self.appMode = mode
        }
    }

    func completeOnboarding() {
        hasCompletedOnboarding = true
        defaults.set(true, forKey: "hasCompletedOnboarding")
        currentScreen = .main
    }

    func setAppMode(_ mode: AppMode) {
        appMode = mode
        defaults.set(mode.rawValue, forKey: "appMode")
    }

    func signOut() {
        hasCompletedOnboarding = false
        defaults.set(false, forKey: "hasCompletedOnboarding")
        defaults.removeObject(forKey: "appMode")
        currentScreen = .onboarding
    }

    func determineInitialScreen() {
        if AuthService.shared.isAuthenticated && hasCompletedOnboarding {
            currentScreen = .main
        } else {
            currentScreen = .onboarding
        }
    }
}
