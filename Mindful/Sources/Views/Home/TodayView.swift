import SwiftUI

struct TodayView: View {
    @EnvironmentObject var appState: AppState
    @StateObject private var viewModel = TodayViewModel()
    @State private var showEmergencyKit = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: MindfulSpacing.lg) {
                    // Greeting + Streak
                    HStack {
                        VStack(alignment: .leading, spacing: MindfulSpacing.xs) {
                            Text(greeting)
                                .font(MindfulFont.title(26))
                                .foregroundStyle(Color.MindfulTheme.darkText)

                            Text(formattedDate)
                                .font(MindfulFont.caption())
                                .foregroundStyle(Color.MindfulTheme.secondaryText)
                        }

                        Spacer()

                        StreakBadge(count: viewModel.currentStreak)
                    }

                    // Stats Grid
                    LazyVGrid(columns: [
                        GridItem(.flexible()),
                        GridItem(.flexible())
                    ], spacing: MindfulSpacing.md) {
                        StatCard(
                            title: L10n.Today.timeReclaimed,
                            value: "\(viewModel.minutesReclaimed) min",
                            icon: "clock.arrow.circlepath",
                            color: Color.MindfulTheme.success
                        )

                        StatCard(
                            title: L10n.Today.frictionMoments,
                            value: "\(viewModel.completedFriction)/\(viewModel.totalFriction)",
                            icon: "hand.raised.fill",
                            color: Color.MindfulTheme.primary
                        )
                    }

                    // Daily Challenge Card
                    if let challenge = viewModel.todayChallenge {
                        DailyChallengeCard(challenge: challenge) {
                            viewModel.completeChallenge()
                        }
                    }

                    // Quick Meditation CTA
                    QuickMeditationCard()

                    // Today's Friction Timeline
                    if !viewModel.todaySessions.isEmpty {
                        FrictionTimelineCard(sessions: viewModel.todaySessions)
                    }

                    Spacer(minLength: MindfulSpacing.xxl)
                }
                .padding(.horizontal, MindfulSpacing.lg)
                .padding(.top, MindfulSpacing.md)
            }
            .background(Color.MindfulTheme.background)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        showEmergencyKit = true
                    } label: {
                        Image(systemName: "cross.circle.fill")
                            .foregroundStyle(Color.MindfulTheme.error)
                    }
                }
            }
            .sheet(isPresented: $showEmergencyKit) {
                EmergencyKitView()
            }
            .task {
                await viewModel.loadData()
            }
            .refreshable {
                await viewModel.loadData()
            }
        }
    }

    private var greeting: String {
        let hour = Calendar.current.component(.hour, from: Date())
        switch hour {
        case 5..<12: return "Good morning"
        case 12..<17: return "Good afternoon"
        case 17..<22: return "Good evening"
        default: return "Good night"
        }
    }

    private var formattedDate: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "EEEE, MMMM d"
        return formatter.string(from: Date())
    }
}

// MARK: - Daily Challenge Card

struct DailyChallengeCard: View {
    let challenge: DailyChallenge
    let onComplete: () -> Void

    var body: some View {
        MindfulCard {
            VStack(alignment: .leading, spacing: MindfulSpacing.md) {
                HStack {
                    Image(systemName: "target")
                        .foregroundStyle(Color.MindfulTheme.accent)
                    Text(L10n.Today.dailyChallenge)
                        .font(MindfulFont.bodyMedium())
                        .foregroundStyle(Color.MindfulTheme.darkText)
                    Spacer()
                    if challenge.isCompleted {
                        Image(systemName: "checkmark.circle.fill")
                            .foregroundStyle(Color.MindfulTheme.success)
                    }
                }

                Text(challenge.challengeText)
                    .font(MindfulFont.body())
                    .foregroundStyle(Color.MindfulTheme.secondaryText)
                    .fixedSize(horizontal: false, vertical: true)

                if !challenge.isCompleted {
                    MindfulButton(title: "Mark as completed", style: .secondary) {
                        onComplete()
                    }
                }
            }
        }
    }
}

// MARK: - Quick Meditation Card

struct QuickMeditationCard: View {
    @State private var showPlayer = false

    var body: some View {
        Button {
            showPlayer = true
        } label: {
            HStack(spacing: MindfulSpacing.md) {
                ZStack {
                    Circle()
                        .fill(Color.MindfulTheme.primary.opacity(0.15))
                        .frame(width: 48, height: 48)
                    Image(systemName: "wind")
                        .font(.title3)
                        .foregroundStyle(Color.MindfulTheme.primary)
                }

                VStack(alignment: .leading, spacing: 2) {
                    Text(L10n.Today.quickMeditation)
                        .font(MindfulFont.bodyMedium())
                        .foregroundStyle(Color.MindfulTheme.darkText)
                    Text("2 min — Anchor Breathing")
                        .font(MindfulFont.caption())
                        .foregroundStyle(Color.MindfulTheme.secondaryText)
                }

                Spacer()

                Image(systemName: "play.circle.fill")
                    .font(.title)
                    .foregroundStyle(Color.MindfulTheme.primary)
            }
            .padding(MindfulSpacing.md)
            .background(Color.MindfulTheme.surface)
            .clipShape(RoundedRectangle(cornerRadius: MindfulRadius.lg))
            .shadow(color: Color.MindfulTheme.cardShadow, radius: 6, x: 0, y: 2)
        }
        .sheet(isPresented: $showPlayer) {
            MeditationPlayerView(track: MeditationTrack.mvpLibrary[0]) {
                showPlayer = false
            }
        }
    }
}

// MARK: - Friction Timeline Card

struct FrictionTimelineCard: View {
    let sessions: [FrictionSession]

    var body: some View {
        MindfulCard {
            VStack(alignment: .leading, spacing: MindfulSpacing.md) {
                Text(L10n.Today.frictionMoments)
                    .font(MindfulFont.bodyMedium())
                    .foregroundStyle(Color.MindfulTheme.darkText)

                ForEach(sessions.prefix(5)) { session in
                    HStack(spacing: MindfulSpacing.md) {
                        Circle()
                            .fill(session.outcome == .completed ? Color.MindfulTheme.success : Color.MindfulTheme.error)
                            .frame(width: 8, height: 8)

                        VStack(alignment: .leading, spacing: 2) {
                            Text("Level \(session.frictionLevel) — \(session.outcome.rawValue.capitalized)")
                                .font(MindfulFont.label())
                                .foregroundStyle(Color.MindfulTheme.darkText)

                            Text(timeString(from: session.triggeredAt))
                                .font(MindfulFont.caption(12))
                                .foregroundStyle(Color.MindfulTheme.tertiaryText)
                        }

                        Spacer()
                    }
                }
            }
        }
    }

    private func timeString(from date: Date) -> String {
        let formatter = DateFormatter()
        formatter.timeStyle = .short
        return formatter.string(from: date)
    }
}

// MARK: - TodayViewModel

@MainActor
final class TodayViewModel: ObservableObject {
    @Published var currentStreak = 0
    @Published var minutesReclaimed = 0
    @Published var completedFriction = 0
    @Published var totalFriction = 0
    @Published var todayChallenge: DailyChallenge?
    @Published var todaySessions: [FrictionSession] = []

    func loadData() async {
        guard let userId = AuthService.shared.currentUserId else { return }

        do {
            // Load streak
            if let streak = try await SupabaseService.shared.getStreak(userId: userId) {
                currentStreak = streak.currentStreak
                minutesReclaimed = streak.totalMinutesReclaimed
            }

            // Load today's sessions
            todaySessions = try await SupabaseService.shared.getTodaySessions(userId: userId)
            totalFriction = todaySessions.count
            completedFriction = todaySessions.filter { $0.outcome == .completed }.count

            // Load challenge
            todayChallenge = try await SupabaseService.shared.getTodayChallenge(userId: userId)
            if todayChallenge == nil {
                let newChallenge = DailyChallenge.generateFreeChallenge(for: userId)
                try await SupabaseService.shared.saveChallenge(newChallenge)
                todayChallenge = newChallenge
            }
        } catch {
            print("Error loading today data: \(error)")
        }
    }

    func completeChallenge() {
        guard var challenge = todayChallenge else { return }
        challenge = DailyChallenge(
            id: challenge.id,
            userId: challenge.userId,
            date: challenge.date,
            challengeText: challenge.challengeText,
            challengeType: challenge.challengeType,
            isCompleted: true
        )
        todayChallenge = challenge

        Task {
            try? await SupabaseService.shared.saveChallenge(challenge)
        }
    }
}
