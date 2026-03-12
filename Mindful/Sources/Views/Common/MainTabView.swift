import SwiftUI

struct MainTabView: View {
    @EnvironmentObject var appState: AppState
    @State private var selectedTab = 0

    var body: some View {
        TabView(selection: $selectedTab) {
            TodayView()
                .tabItem {
                    Label(L10n.Tab.today, systemImage: "sun.max.fill")
                }
                .tag(0)

            MeditationLibraryView()
                .tabItem {
                    Label(L10n.Tab.breathe, systemImage: "wind")
                }
                .tag(1)

            ProgressDashboardView()
                .tabItem {
                    Label(L10n.Tab.progress, systemImage: "chart.line.uptrend.xyaxis")
                }
                .tag(2)

            if appState.appMode == .familyParent {
                ParentDashboardView()
                    .tabItem {
                        Label(L10n.Tab.family, systemImage: "person.2.fill")
                    }
                    .tag(3)
            }

            SettingsView()
                .tabItem {
                    Label(L10n.Tab.settings, systemImage: "gearshape.fill")
                }
                .tag(appState.appMode == .familyParent ? 4 : 3)
        }
        .tint(Color.MindfulTheme.primary)
    }
}
