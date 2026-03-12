import SwiftUI

struct MeditationPlayerView: View {
    let track: MeditationTrack
    var onComplete: (() -> Void)?

    @State private var isPlaying = false
    @State private var currentStepIndex = 0
    @State private var elapsed: TimeInterval = 0
    @State private var breathPhase: String = ""
    @State private var timer: Timer?
    @Environment(\.dismiss) private var dismiss

    private var currentStep: MeditationStep? {
        guard currentStepIndex < track.instructions.count else { return nil }
        return track.instructions[currentStepIndex]
    }

    private var progress: Double {
        guard track.durationSeconds > 0 else { return 0 }
        return min(elapsed / Double(track.durationSeconds), 1.0)
    }

    var body: some View {
        ZStack {
            // Background gradient
            LinearGradient(
                colors: track.gradientColors.map { Color(hex: $0).opacity(0.15) },
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()

            VStack(spacing: MindfulSpacing.xl) {
                // Close button
                HStack {
                    Button {
                        stopTimer()
                        dismiss()
                    } label: {
                        Image(systemName: "xmark.circle.fill")
                            .font(.title2)
                            .foregroundStyle(Color.MindfulTheme.secondaryText)
                    }
                    Spacer()
                }
                .padding(.horizontal, MindfulSpacing.lg)

                Spacer()

                // Breathing animation
                BreathingCircle(isAnimating: $isPlaying, size: 220)
                    .frame(height: 280)

                // Phase indicator
                Text(breathPhase)
                    .font(MindfulFont.heading(20))
                    .foregroundStyle(Color.MindfulTheme.primary)
                    .animation(.easeInOut(duration: 0.5), value: breathPhase)

                // Current instruction
                if let step = currentStep {
                    Text(step.instruction)
                        .font(MindfulFont.body(18))
                        .foregroundStyle(Color.MindfulTheme.darkText)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, MindfulSpacing.xl)
                        .transition(.opacity)
                        .id(currentStepIndex)
                }

                Spacer()

                // Progress bar
                VStack(spacing: MindfulSpacing.md) {
                    ProgressView(value: progress)
                        .tint(Color(hex: track.gradientColors[0]))
                        .padding(.horizontal, MindfulSpacing.xl)

                    Text(timeString(from: elapsed) + " / " + timeString(from: Double(track.durationSeconds)))
                        .font(MindfulFont.caption())
                        .foregroundStyle(Color.MindfulTheme.secondaryText)
                }

                // Play/Pause controls
                HStack(spacing: MindfulSpacing.xl) {
                    Button {
                        togglePlayback()
                    } label: {
                        Image(systemName: isPlaying ? "pause.circle.fill" : "play.circle.fill")
                            .font(.system(size: 64))
                            .foregroundStyle(Color(hex: track.gradientColors[0]))
                    }
                }
                .padding(.bottom, MindfulSpacing.xxl)
            }
        }
        .onDisappear {
            stopTimer()
        }
    }

    private func togglePlayback() {
        if isPlaying {
            pauseTimer()
        } else {
            startTimer()
        }
    }

    private func startTimer() {
        isPlaying = true
        updateBreathPhase()

        timer = Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { _ in
            Task { @MainActor in
                elapsed += 1

                // Check if current step is done
                if let step = currentStep {
                    let stepStart = cumulativeDuration(upTo: currentStepIndex)
                    let stepEnd = stepStart + Double(step.durationSeconds)

                    if elapsed >= stepEnd {
                        if currentStepIndex < track.instructions.count - 1 {
                            currentStepIndex += 1
                            updateBreathPhase()
                        }
                    }
                }

                // Check completion
                if elapsed >= Double(track.durationSeconds) {
                    complete()
                }
            }
        }
    }

    private func pauseTimer() {
        isPlaying = false
        timer?.invalidate()
        timer = nil
    }

    private func stopTimer() {
        isPlaying = false
        timer?.invalidate()
        timer = nil
    }

    private func complete() {
        stopTimer()
        onComplete?()
    }

    private func updateBreathPhase() {
        if let step = currentStep, let phase = step.breathPhase {
            switch phase {
            case .inhale: breathPhase = L10n.Friction.breathingInhale
            case .hold: breathPhase = L10n.Friction.breathingHold
            case .exhale: breathPhase = L10n.Friction.breathingExhale
            case .pause: breathPhase = ""
            }
        } else {
            breathPhase = ""
        }
    }

    private func cumulativeDuration(upTo index: Int) -> Double {
        track.instructions.prefix(index).reduce(0) { $0 + Double($1.durationSeconds) }
    }

    private func timeString(from seconds: Double) -> String {
        let mins = Int(seconds) / 60
        let secs = Int(seconds) % 60
        return String(format: "%d:%02d", mins, secs)
    }
}
