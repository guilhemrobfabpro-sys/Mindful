import SwiftUI

/// Weekly structured CBT exercise screen
struct CBTExerciseView: View {
    let exercise: CBTEngine.WeeklyExercise
    var onComplete: (() -> Void)?

    @State private var currentStepIndex = 0
    @State private var freeTextInputs: [String] = []
    @State private var scaleValues: [Int] = []
    @State private var multiSelections: [Set<String>] = []
    @Environment(\.dismiss) private var dismiss

    private var currentStep: CBTEngine.ExerciseStep? {
        guard currentStepIndex < exercise.steps.count else { return nil }
        return exercise.steps[currentStepIndex]
    }

    private var isLastStep: Bool {
        currentStepIndex >= exercise.steps.count - 1
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                // Progress
                ProgressView(value: Double(currentStepIndex + 1), total: Double(exercise.steps.count))
                    .tint(Color.MindfulTheme.primary)
                    .padding(.horizontal, MindfulSpacing.lg)
                    .padding(.top, MindfulSpacing.sm)

                ScrollView {
                    VStack(spacing: MindfulSpacing.xl) {
                        // Week & title
                        VStack(spacing: MindfulSpacing.sm) {
                            Text("Week \(exercise.weekNumber)")
                                .font(MindfulFont.caption())
                                .foregroundStyle(Color.MindfulTheme.primary)
                                .padding(.horizontal, MindfulSpacing.md)
                                .padding(.vertical, MindfulSpacing.xs)
                                .background(Color.MindfulTheme.primary.opacity(0.1))
                                .clipShape(Capsule())

                            Text(exercise.title)
                                .font(MindfulFont.title())
                                .foregroundStyle(Color.MindfulTheme.darkText)
                        }
                        .padding(.top, MindfulSpacing.lg)

                        // Current step content
                        if let step = currentStep {
                            VStack(alignment: .leading, spacing: MindfulSpacing.lg) {
                                Text(step.instruction)
                                    .font(MindfulFont.body(17))
                                    .foregroundStyle(Color.MindfulTheme.darkText)
                                    .fixedSize(horizontal: false, vertical: true)
                                    .lineSpacing(4)

                                stepInput(for: step)
                            }
                            .padding(MindfulSpacing.lg)
                            .background(Color.MindfulTheme.surface)
                            .clipShape(RoundedRectangle(cornerRadius: MindfulRadius.lg))
                            .shadow(color: Color.MindfulTheme.cardShadow, radius: 6, x: 0, y: 2)
                            .transition(.asymmetric(
                                insertion: .move(edge: .trailing).combined(with: .opacity),
                                removal: .move(edge: .leading).combined(with: .opacity)
                            ))
                            .id(currentStepIndex)
                        }

                        // Navigation
                        HStack(spacing: MindfulSpacing.md) {
                            if currentStepIndex > 0 {
                                MindfulButton(title: "Back", style: .outline) {
                                    withAnimation {
                                        currentStepIndex -= 1
                                    }
                                }
                            }

                            MindfulButton(title: isLastStep ? "Complete" : L10n.Onboarding.next) {
                                if isLastStep {
                                    completeExercise()
                                } else {
                                    withAnimation {
                                        currentStepIndex += 1
                                    }
                                }
                            }
                        }

                        // Estimated time
                        Text("\(exercise.estimatedMinutes) min estimated")
                            .font(MindfulFont.caption())
                            .foregroundStyle(Color.MindfulTheme.tertiaryText)

                        Spacer(minLength: MindfulSpacing.xxl)
                    }
                    .padding(.horizontal, MindfulSpacing.lg)
                }
            }
            .background(Color.MindfulTheme.background)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Close") { dismiss() }
                        .foregroundStyle(Color.MindfulTheme.secondaryText)
                }
            }
            .onAppear {
                // Initialize input arrays
                freeTextInputs = Array(repeating: "", count: exercise.steps.count)
                scaleValues = Array(repeating: 3, count: exercise.steps.count)
                multiSelections = Array(repeating: [], count: exercise.steps.count)
            }
        }
    }

    @ViewBuilder
    private func stepInput(for step: CBTEngine.ExerciseStep) -> some View {
        switch step.type {
        case .text:
            EmptyView() // Read-only instruction

        case .freeText:
            TextField("Write your thoughts...", text: Binding(
                get: { freeTextInputs.indices.contains(currentStepIndex) ? freeTextInputs[currentStepIndex] : "" },
                set: { if freeTextInputs.indices.contains(currentStepIndex) { freeTextInputs[currentStepIndex] = $0 } }
            ), axis: .vertical)
            .textFieldStyle(MindfulTextFieldStyle())
            .lineLimit(3...6)

        case .scale:
            VStack(spacing: MindfulSpacing.sm) {
                HStack(spacing: MindfulSpacing.md) {
                    ForEach(1...5, id: \.self) { value in
                        Button {
                            if scaleValues.indices.contains(currentStepIndex) {
                                scaleValues[currentStepIndex] = value
                            }
                        } label: {
                            Text("\(value)")
                                .font(MindfulFont.bodyMedium())
                                .foregroundStyle(
                                    scaleValues.indices.contains(currentStepIndex) && scaleValues[currentStepIndex] == value
                                        ? .white
                                        : Color.MindfulTheme.darkText
                                )
                                .frame(width: 44, height: 44)
                                .background(
                                    scaleValues.indices.contains(currentStepIndex) && scaleValues[currentStepIndex] == value
                                        ? Color.MindfulTheme.primary
                                        : Color.MindfulTheme.surfaceSecondary
                                )
                                .clipShape(Circle())
                        }
                    }
                }
            }

        case .singleChoice, .multiChoice:
            EmptyView() // Handled by multi-choice in assessment
        }
    }

    private func completeExercise() {
        guard let userId = AuthService.shared.currentUserId else { return }

        let log = CBTLog(
            id: UUID(),
            userId: userId,
            sessionId: nil,
            exerciseType: .weeklyExercise,
            thoughtIdentified: freeTextInputs.first { !$0.isEmpty },
            reframeText: nil,
            completedAt: Date(),
            triggerCategory: nil
        )

        Task {
            try? await SupabaseService.shared.saveCBTLog(log)
        }

        onComplete?()
        dismiss()
    }
}
