import SwiftUI

struct ProgressDashboardView: View {
    @StateObject private var viewModel = ProgressViewModel()
    @EnvironmentObject var subscriptionService: SubscriptionService

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: MindfulSpacing.lg) {

                    // Streak Section
                    MindfulCard {
                        VStack(spacing: MindfulSpacing.md) {
                            HStack {
                                VStack(alignment: .leading, spacing: MindfulSpacing.xs) {
                                    Text(L10n.Progress.currentStreak)
                                        .font(MindfulFont.caption())
                                        .foregroundStyle(Color.MindfulTheme.secondaryText)

                                    HStack(alignment: .firstTextBaseline, spacing: 4) {
                                        Text("\(viewModel.streak.currentStreak)")
                                            .font(.system(size: 48, weight: .bold, design: .rounded))
                                            .foregroundStyle(Color.MindfulTheme.primary)
                                        Text(L10n.Progress.days)
                                            .font(MindfulFont.body())
                                            .foregroundStyle(Color.MindfulTheme.secondaryText)
                                    }
                                }

                                Spacer()

                                ProgressRing(
                                    progress: Double(viewModel.streak.currentStreak) / 30.0,
                                    size: 80,
                                    lineWidth: 8
                                )
                                .overlay {
                                    Image(systemName: "flame.fill")
                                        .font(.title2)
                                        .foregroundStyle(Color.MindfulTheme.accent)
                                }
                            }

                            // Streak stats row
                            HStack(spacing: MindfulSpacing.lg) {
                                MiniStat(
                                    label: L10n.Progress.longestStreak,
                                    value: "\(viewModel.streak.longestStreak) days"
                                )
                                MiniStat(
                                    label: L10n.Progress.totalReclaimed,
                                    value: viewModel.streak.reclaimedEquivalent
                                )
                            }
                        }
                    }

                    // Weekly Activity Chart
                    MindfulCard {
                        VStack(alignment: .leading, spacing: MindfulSpacing.md) {
                            Text(L10n.Progress.thisWeek)
                                .font(MindfulFont.bodyMedium())
                                .foregroundStyle(Color.MindfulTheme.darkText)

                            WeeklyBarChart(data: viewModel.weeklyData)
                        }
                    }

                    // CBT Progress
                    MindfulCard {
                        VStack(alignment: .leading, spacing: MindfulSpacing.md) {
                            HStack {
                                Text(L10n.Progress.cbtCompleted)
                                    .font(MindfulFont.bodyMedium())
                                    .foregroundStyle(Color.MindfulTheme.darkText)
                                Spacer()
                                Text("\(viewModel.cbtCompleted)")
                                    .font(MindfulFont.heading())
                                    .foregroundStyle(Color.MindfulTheme.primary)
                            }

                            // CBT theme breakdown
                            ForEach(viewModel.cbtBreakdown, id: \.theme) { item in
                                HStack {
                                    Text(item.theme)
                                        .font(MindfulFont.caption())
                                        .foregroundStyle(Color.MindfulTheme.secondaryText)
                                    Spacer()
                                    Text("\(item.count)")
                                        .font(MindfulFont.label())
                                        .foregroundStyle(Color.MindfulTheme.darkText)
                                }
                            }
                        }
                    }

                    // Friction Stats
                    MindfulCard {
                        VStack(alignment: .leading, spacing: MindfulSpacing.md) {
                            Text("Friction Overview")
                                .font(MindfulFont.bodyMedium())
                                .foregroundStyle(Color.MindfulTheme.darkText)

                            HStack(spacing: MindfulSpacing.lg) {
                                FrictionStat(
                                    label: L10n.Today.completed,
                                    value: viewModel.totalCompleted,
                                    color: Color.MindfulTheme.success
                                )
                                FrictionStat(
                                    label: L10n.Today.bypassed,
                                    value: viewModel.totalBypassed,
                                    color: Color.MindfulTheme.error
                                )
                            }

                            // Bypass rate
                            if viewModel.totalCompleted + viewModel.totalBypassed > 0 {
                                let bypassRate = Double(viewModel.totalBypassed) / Double(viewModel.totalCompleted + viewModel.totalBypassed)
                                HStack {
                                    Text("Bypass rate")
                                        .font(MindfulFont.caption())
                                        .foregroundStyle(Color.MindfulTheme.secondaryText)
                                    Spacer()
                                    Text(String(format: "%.0f%%", bypassRate * 100))
                                        .font(MindfulFont.bodyMedium())
                                        .foregroundStyle(bypassRate > 0.35 ? Color.MindfulTheme.error : Color.MindfulTheme.success)
                                }
                            }
                        }
                    }

                    // Premium upsell for pattern insights
                    if !subscriptionService.isPremium {
                        PremiumFeatureCard(
                            title: "Pattern Insights",
                            description: "See when and why you scroll most. Get personalized recommendations.",
                            icon: "chart.line.uptrend.xyaxis"
                        )
                    }

                    Spacer(minLength: MindfulSpacing.xxl)
                }
                .padding(.horizontal, MindfulSpacing.lg)
                .padding(.top, MindfulSpacing.md)
            }
            .background(Color.MindfulTheme.background)
            .navigationTitle(L10n.Progress.title)
            .task {
                await viewModel.loadData()
            }
        }
    }
}

// MARK: - Supporting Views

struct MiniStat: View {
    let label: String
    let value: String

    var body: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(label)
                .font(MindfulFont.caption(11))
                .foregroundStyle(Color.MindfulTheme.tertiaryText)
            Text(value)
                .font(MindfulFont.label())
                .foregroundStyle(Color.MindfulTheme.darkText)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

struct FrictionStat: View {
    let label: String
    let value: Int
    let color: Color

    var body: some View {
        VStack(spacing: 4) {
            Text("\(value)")
                .font(MindfulFont.heading())
                .foregroundStyle(color)
            Text(label)
                .font(MindfulFont.caption())
                .foregroundStyle(Color.MindfulTheme.secondaryText)
        }
        .frame(maxWidth: .infinity)
    }
}

struct WeeklyBarChart: View {
    let data: [ProgressViewModel.DayData]

    private let dayLabels = ["Mon", "Tue", "Wed", "Thu", "Fri", "Sat", "Sun"]

    var body: some View {
        HStack(alignment: .bottom, spacing: MindfulSpacing.sm) {
            ForEach(Array(data.enumerated()), id: \.offset) { index, day in
                VStack(spacing: 4) {
                    RoundedRectangle(cornerRadius: 4)
                        .fill(day.isToday ? Color.MindfulTheme.primary : Color.MindfulTheme.primary.opacity(0.3))
                        .frame(width: 32, height: max(4, CGFloat(day.minutes) * 2))
                        .animation(.easeInOut, value: day.minutes)

                    Text(dayLabels[index % 7])
                        .font(MindfulFont.caption(10))
                        .foregroundStyle(day.isToday ? Color.MindfulTheme.primary : Color.MindfulTheme.tertiaryText)
                }
            }
        }
        .frame(height: 100)
        .frame(maxWidth: .infinity)
    }
}

struct PremiumFeatureCard: View {
    let title: String
    let description: String
    let icon: String

    var body: some View {
        HStack(spacing: MindfulSpacing.md) {
            Image(systemName: icon)
                .font(.title2)
                .foregroundStyle(Color.MindfulTheme.accent)
                .frame(width: 40)

            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(MindfulFont.bodyMedium())
                    .foregroundStyle(Color.MindfulTheme.darkText)
                Text(description)
                    .font(MindfulFont.caption())
                    .foregroundStyle(Color.MindfulTheme.secondaryText)
            }

            Spacer()

            Image(systemName: "lock.fill")
                .foregroundStyle(Color.MindfulTheme.accent)
        }
        .padding(MindfulSpacing.md)
        .background(Color.MindfulTheme.accent.opacity(0.08))
        .clipShape(RoundedRectangle(cornerRadius: MindfulRadius.lg))
    }
}

// MARK: - ProgressViewModel

@MainActor
final class ProgressViewModel: ObservableObject {
    struct DayData {
        let minutes: Int
        let isToday: Bool
    }

    struct CBTBreakdownItem {
        let theme: String
        let count: Int
    }

    @Published var streak = UserStreak(
        userId: UUID(),
        currentStreak: 0,
        longestStreak: 0,
        lastActiveDate: nil,
        totalMinutesReclaimed: 0,
        streakProtectionUsedThisWeek: false
    )
    @Published var weeklyData: [DayData] = (0..<7).map { DayData(minutes: 0, isToday: $0 == Calendar.current.component(.weekday, from: Date()) - 2) }
    @Published var cbtCompleted = 0
    @Published var cbtBreakdown: [CBTBreakdownItem] = []
    @Published var totalCompleted = 0
    @Published var totalBypassed = 0

    func loadData() async {
        guard let userId = AuthService.shared.currentUserId else { return }

        do {
            if let s = try await SupabaseService.shared.getStreak(userId: userId) {
                streak = s
            }

            let logs = try await SupabaseService.shared.getCBTLogs(userId: userId)
            cbtCompleted = logs.count

            // Build breakdown
            var themes: [String: Int] = [:]
            for log in logs {
                let key = log.exerciseType.rawValue.replacingOccurrences(of: "_", with: " ").capitalized
                themes[key, default: 0] += 1
            }
            cbtBreakdown = themes.map { CBTBreakdownItem(theme: $0.key, count: $0.value) }
                .sorted { $0.count > $1.count }

            let sessions = try await SupabaseService.shared.getTodaySessions(userId: userId)
            totalCompleted = sessions.filter { $0.outcome == .completed }.count
            totalBypassed = sessions.filter { $0.outcome == .bypassed }.count

        } catch {
            print("Error loading progress: \(error)")
        }
    }
}
