import SwiftUI

/// End-of-Day Recap — Delivered at 20:00, full-screen inside the app
struct EndOfDayRecapView: View {
    @StateObject private var viewModel = RecapViewModel()
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: MindfulSpacing.xl) {
                    // Header
                    VStack(spacing: MindfulSpacing.md) {
                        Text(L10n.Recap.title)
                            .font(MindfulFont.title())
                            .foregroundStyle(Color.MindfulTheme.darkText)

                        Text(todayDateString)
                            .font(MindfulFont.caption())
                            .foregroundStyle(Color.MindfulTheme.secondaryText)
                    }
                    .padding(.top, MindfulSpacing.lg)

                    // Minutes Reclaimed — Hero number
                    VStack(spacing: MindfulSpacing.sm) {
                        Text("\(viewModel.minutesReclaimed)")
                            .font(.system(size: 64, weight: .bold, design: .rounded))
                            .foregroundStyle(Color.MindfulTheme.primary)

                        Text("minutes reclaimed today")
                            .font(MindfulFont.body())
                            .foregroundStyle(Color.MindfulTheme.secondaryText)
                    }
                    .padding(MindfulSpacing.lg)
                    .frame(maxWidth: .infinity)
                    .background(Color.MindfulTheme.primary.opacity(0.06))
                    .clipShape(RoundedRectangle(cornerRadius: MindfulRadius.xl))

                    // Friction Summary
                    HStack(spacing: MindfulSpacing.md) {
                        RecapStat(
                            value: "\(viewModel.completedCount)",
                            label: L10n.Today.completed,
                            color: Color.MindfulTheme.success
                        )
                        RecapStat(
                            value: "\(viewModel.bypassedCount)",
                            label: L10n.Today.bypassed,
                            color: Color.MindfulTheme.error
                        )
                    }

                    // Top Moment
                    if let topMoment = viewModel.topMoment {
                        MindfulCard {
                            VStack(alignment: .leading, spacing: MindfulSpacing.sm) {
                                Label {
                                    Text(L10n.Recap.topMoment)
                                        .font(MindfulFont.bodyMedium())
                                } icon: {
                                    Image(systemName: "star.fill")
                                        .foregroundStyle(Color.MindfulTheme.accent)
                                }

                                Text(topMoment)
                                    .font(MindfulFont.body())
                                    .foregroundStyle(Color.MindfulTheme.secondaryText)
                            }
                        }
                    }

                    // Insight
                    if let insight = viewModel.insight {
                        MindfulCard {
                            VStack(alignment: .leading, spacing: MindfulSpacing.sm) {
                                Label {
                                    Text(L10n.Recap.insight)
                                        .font(MindfulFont.bodyMedium())
                                } icon: {
                                    Image(systemName: "lightbulb.fill")
                                        .foregroundStyle(Color.MindfulTheme.accent)
                                }

                                Text(insight)
                                    .font(MindfulFont.body())
                                    .foregroundStyle(Color.MindfulTheme.secondaryText)
                            }
                        }
                    }

                    // Tomorrow's Challenge
                    if let challenge = viewModel.tomorrowChallenge {
                        MindfulCard {
                            VStack(alignment: .leading, spacing: MindfulSpacing.sm) {
                                Label {
                                    Text(L10n.Recap.tomorrowChallenge)
                                        .font(MindfulFont.bodyMedium())
                                } icon: {
                                    Image(systemName: "target")
                                        .foregroundStyle(Color.MindfulTheme.primary)
                                }

                                Text(challenge)
                                    .font(MindfulFont.body())
                                    .foregroundStyle(Color.MindfulTheme.secondaryText)
                            }
                        }
                    }

                    // Streak status
                    HStack {
                        Image(systemName: "flame.fill")
                            .foregroundStyle(Color.MindfulTheme.accent)
                        Text("Streak: \(viewModel.currentStreak) days")
                            .font(MindfulFont.bodyMedium())
                            .foregroundStyle(Color.MindfulTheme.darkText)
                    }
                    .padding(MindfulSpacing.md)
                    .frame(maxWidth: .infinity)
                    .background(Color.MindfulTheme.accent.opacity(0.08))
                    .clipShape(RoundedRectangle(cornerRadius: MindfulRadius.md))

                    Spacer(minLength: MindfulSpacing.xxl)
                }
                .padding(.horizontal, MindfulSpacing.lg)
            }
            .background(Color.MindfulTheme.background)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") { dismiss() }
                        .foregroundStyle(Color.MindfulTheme.primary)
                }
            }
            .task {
                await viewModel.loadRecapData()
            }
        }
    }

    private var todayDateString: String {
        let formatter = DateFormatter()
        formatter.dateStyle = .long
        return formatter.string(from: Date())
    }
}

struct RecapStat: View {
    let value: String
    let label: String
    let color: Color

    var body: some View {
        VStack(spacing: MindfulSpacing.sm) {
            Text(value)
                .font(MindfulFont.heading(32))
                .foregroundStyle(color)
            Text(label)
                .font(MindfulFont.caption())
                .foregroundStyle(Color.MindfulTheme.secondaryText)
        }
        .frame(maxWidth: .infinity)
        .padding(MindfulSpacing.md)
        .background(Color.MindfulTheme.surface)
        .clipShape(RoundedRectangle(cornerRadius: MindfulRadius.md))
        .shadow(color: Color.MindfulTheme.cardShadow, radius: 4, x: 0, y: 1)
    }
}

// MARK: - RecapViewModel

@MainActor
final class RecapViewModel: ObservableObject {
    @Published var minutesReclaimed = 0
    @Published var completedCount = 0
    @Published var bypassedCount = 0
    @Published var topMoment: String?
    @Published var insight: String?
    @Published var tomorrowChallenge: String?
    @Published var currentStreak = 0

    func loadRecapData() async {
        guard let userId = AuthService.shared.currentUserId else { return }

        do {
            let sessions = try await SupabaseService.shared.getTodaySessions(userId: userId)
            completedCount = sessions.filter { $0.outcome == .completed }.count
            bypassedCount = sessions.filter { $0.outcome == .bypassed }.count

            if let streak = try await SupabaseService.shared.getStreak(userId: userId) {
                currentStreak = streak.currentStreak
                minutesReclaimed = streak.totalMinutesReclaimed
            }

            // Generate contextual messages
            if completedCount > bypassedCount {
                topMoment = "You stayed strong \(completedCount) times today. That's real progress!"
            } else if completedCount > 0 {
                topMoment = "You completed \(completedCount) mindful pause\(completedCount == 1 ? "" : "s"). Every one counts."
            }

            if bypassedCount > 2 {
                insight = "You had a challenging day. Tomorrow, try setting your phone in another room during your toughest hours."
            } else if completedCount >= 3 {
                insight = "You're building a strong pattern of mindful pauses. Keep it up!"
            }

            tomorrowChallenge = DailyChallenge.freeTemplates.randomElement()

        } catch {
            print("Error loading recap: \(error)")
        }
    }
}
