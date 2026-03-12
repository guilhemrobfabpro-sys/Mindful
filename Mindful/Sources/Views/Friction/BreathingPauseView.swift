import SwiftUI

/// Level 2 — Breathing Pause: 60-second guided breathing. Can skip after 15 sec.
struct BreathingPauseView: View {
    let onComplete: () -> Void
    let onSkip: () -> Void

    @State private var isAnimating = true
    @State private var elapsed: TimeInterval = 0
    @State private var breathPhase = "Breathe in"
    @State private var canSkip = false
    @State private var timer: Timer?

    private let totalDuration: TimeInterval = 60
    private let skipThreshold: TimeInterval = 15

    var body: some View {
        ZStack {
            // Deep teal gradient background
            LinearGradient(
                colors: [
                    Color.MindfulTheme.breathingStart,
                    Color.MindfulTheme.breathingEnd
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()

            VStack(spacing: MindfulSpacing.xl) {
                Spacer()

                // Title
                Text(L10n.Friction.breathingTitle)
                    .font(MindfulFont.title())
                    .foregroundStyle(.white)

                // Breathing circle animation
                BreathingCircle(isAnimating: $isAnimating, size: 240)
                    .frame(height: 300)

                // Phase text
                Text(breathPhase)
                    .font(MindfulFont.heading(24))
                    .foregroundStyle(.white.opacity(0.9))
                    .animation(.easeInOut(duration: 0.5), value: breathPhase)

                // Timer
                Text(timeRemaining)
                    .font(MindfulFont.caption())
                    .foregroundStyle(.white.opacity(0.5))

                Spacer()

                // Skip button (appears after 15 seconds)
                if canSkip {
                    Button {
                        cleanup()
                        onSkip()
                    } label: {
                        Text(L10n.Onboarding.skip)
                            .font(MindfulFont.label())
                            .foregroundStyle(.white.opacity(0.6))
                            .padding(.horizontal, MindfulSpacing.lg)
                            .padding(.vertical, MindfulSpacing.sm)
                    }
                    .transition(.opacity)
                }

                Spacer(minLength: MindfulSpacing.lg)
            }
        }
        .onAppear {
            startBreathing()
        }
        .onDisappear {
            cleanup()
        }
    }

    private var timeRemaining: String {
        let remaining = max(0, Int(totalDuration - elapsed))
        return "\(remaining)s"
    }

    private func startBreathing() {
        timer = Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { _ in
            Task { @MainActor in
                elapsed += 1

                // Update breath phase (4-7-8 cycle)
                let cyclePosition = Int(elapsed) % 19 // 4+7+8 = 19
                if cyclePosition < 4 {
                    breathPhase = L10n.Friction.breathingInhale
                } else if cyclePosition < 11 {
                    breathPhase = L10n.Friction.breathingHold
                } else {
                    breathPhase = L10n.Friction.breathingExhale
                }

                // Enable skip after threshold
                if elapsed >= skipThreshold && !canSkip {
                    withAnimation { canSkip = true }
                }

                // Complete
                if elapsed >= totalDuration {
                    cleanup()
                    onComplete()
                }
            }
        }
    }

    private func cleanup() {
        isAnimating = false
        timer?.invalidate()
        timer = nil
    }
}
