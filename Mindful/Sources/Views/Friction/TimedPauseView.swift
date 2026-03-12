import SwiftUI

/// Level 4 — Timed Pause: 5-minute wait. Premium only.
struct TimedPauseView: View {
    let onComplete: () -> Void
    let onOverride: () -> Void

    @State private var remainingSeconds: Int = 300 // 5 minutes
    @State private var timer: Timer?
    @State private var showOverrideConfirmation = false

    private var progress: Double {
        1.0 - (Double(remainingSeconds) / 300.0)
    }

    var body: some View {
        ZStack {
            Color(hex: "1A1A2E")
                .ignoresSafeArea()

            VStack(spacing: MindfulSpacing.xl) {
                Spacer()

                // Title
                Text(L10n.Friction.timedPauseTitle)
                    .font(MindfulFont.title())
                    .foregroundStyle(.white)

                Text("This app will be available in:")
                    .font(MindfulFont.body())
                    .foregroundStyle(.white.opacity(0.6))

                // Countdown
                ZStack {
                    ProgressRing(
                        progress: progress,
                        size: 200,
                        lineWidth: 10,
                        color: Color.MindfulTheme.primary
                    )

                    VStack(spacing: 4) {
                        Text(formattedTime)
                            .font(.system(size: 48, weight: .bold, design: .rounded))
                            .foregroundStyle(.white)
                            .monospacedDigit()

                        Text("remaining")
                            .font(MindfulFont.caption())
                            .foregroundStyle(.white.opacity(0.5))
                    }
                }

                // Suggestion
                VStack(spacing: MindfulSpacing.md) {
                    Text("While you wait, try:")
                        .font(MindfulFont.label())
                        .foregroundStyle(.white.opacity(0.6))

                    HStack(spacing: MindfulSpacing.md) {
                        SuggestionPill(icon: "wind", text: "Breathe")
                        SuggestionPill(icon: "figure.walk", text: "Walk")
                        SuggestionPill(icon: "drop.fill", text: "Water")
                    }
                }

                Spacer()

                // Override button (logged)
                Button {
                    showOverrideConfirmation = true
                } label: {
                    Text("I really need to open this app")
                        .font(MindfulFont.caption())
                        .foregroundStyle(.white.opacity(0.3))
                }
                .padding(.bottom, MindfulSpacing.xxl)
            }
        }
        .onAppear {
            startCountdown()
        }
        .onDisappear {
            timer?.invalidate()
        }
        .alert("Override Pause?", isPresented: $showOverrideConfirmation) {
            Button("Cancel", role: .cancel) {}
            Button("Override", role: .destructive) {
                timer?.invalidate()
                onOverride()
            }
        } message: {
            Text("This will be logged in your progress and visible in the parent dashboard if applicable.")
        }
    }

    private var formattedTime: String {
        let minutes = remainingSeconds / 60
        let seconds = remainingSeconds % 60
        return String(format: "%d:%02d", minutes, seconds)
    }

    private func startCountdown() {
        timer = Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { _ in
            Task { @MainActor in
                if remainingSeconds > 0 {
                    remainingSeconds -= 1
                } else {
                    timer?.invalidate()
                    onComplete()
                }
            }
        }
    }
}

struct SuggestionPill: View {
    let icon: String
    let text: String

    var body: some View {
        VStack(spacing: 6) {
            Image(systemName: icon)
                .font(.title3)
            Text(text)
                .font(MindfulFont.caption())
        }
        .foregroundStyle(.white.opacity(0.7))
        .padding(.horizontal, MindfulSpacing.md)
        .padding(.vertical, MindfulSpacing.sm)
        .background(.white.opacity(0.1))
        .clipShape(RoundedRectangle(cornerRadius: MindfulRadius.md))
    }
}
