import SwiftUI

/// Level 3 — CBT Check-In: 2-minute micro-CBT prompt
struct CBTCheckInView: View {
    let onComplete: (CBTLog.TriggerCategory, String) -> Void
    let onBypass: () -> Void

    @State private var currentStep = 0
    @State private var selectedTrigger: CBTLog.TriggerCategory?
    @State private var automaticThought = ""
    @State private var selectedAction: CBTEngine.AlternativeAction?

    private let session = CBTEngine.shared.createMicroCBTSession()

    var body: some View {
        ZStack {
            Color.MindfulTheme.background
                .ignoresSafeArea()

            VStack(spacing: 0) {
                // Progress dots
                HStack(spacing: MindfulSpacing.sm) {
                    ForEach(0..<4, id: \.self) { step in
                        Circle()
                            .fill(step <= currentStep ? Color.MindfulTheme.primary : Color.MindfulTheme.surfaceSecondary)
                            .frame(width: 8, height: 8)
                    }
                }
                .padding(.top, MindfulSpacing.lg)

                // Content
                ScrollView {
                    VStack(spacing: MindfulSpacing.xl) {
                        // Title
                        Text(L10n.Friction.cbtTitle)
                            .font(MindfulFont.title())
                            .foregroundStyle(Color.MindfulTheme.darkText)
                            .padding(.top, MindfulSpacing.lg)

                        switch currentStep {
                        case 0:
                            identifyStep
                        case 1:
                            noticeStep
                        case 2:
                            reframeStep
                        case 3:
                            chooseStep
                        default:
                            EmptyView()
                        }
                    }
                    .padding(.horizontal, MindfulSpacing.lg)
                }
            }
        }
    }

    // MARK: - Step 1: Identify

    private var identifyStep: some View {
        VStack(spacing: MindfulSpacing.lg) {
            Text(L10n.CBT.identify)
                .font(MindfulFont.body(18))
                .foregroundStyle(Color.MindfulTheme.secondaryText)
                .multilineTextAlignment(.center)

            VStack(spacing: MindfulSpacing.sm) {
                ForEach(CBTLog.TriggerCategory.allCases, id: \.self) { trigger in
                    Button {
                        selectedTrigger = trigger
                    } label: {
                        HStack(spacing: MindfulSpacing.md) {
                            Image(systemName: trigger.iconName)
                                .foregroundStyle(
                                    selectedTrigger == trigger
                                        ? Color.MindfulTheme.primary
                                        : Color.MindfulTheme.secondaryText
                                )
                                .frame(width: 24)

                            Text(trigger.displayKey)
                                .font(MindfulFont.body())
                                .foregroundStyle(Color.MindfulTheme.darkText)

                            Spacer()

                            if selectedTrigger == trigger {
                                Image(systemName: "checkmark.circle.fill")
                                    .foregroundStyle(Color.MindfulTheme.primary)
                            }
                        }
                        .padding(MindfulSpacing.md)
                        .background(
                            selectedTrigger == trigger
                                ? Color.MindfulTheme.primary.opacity(0.08)
                                : Color.MindfulTheme.surface
                        )
                        .clipShape(RoundedRectangle(cornerRadius: MindfulRadius.md))
                    }
                }
            }

            MindfulButton(
                title: L10n.Onboarding.next,
                isDisabled: selectedTrigger == nil
            ) {
                withAnimation { currentStep = 1 }
            }
        }
    }

    // MARK: - Step 2: Notice

    private var noticeStep: some View {
        VStack(spacing: MindfulSpacing.lg) {
            Text(L10n.CBT.notice)
                .font(MindfulFont.body(18))
                .foregroundStyle(Color.MindfulTheme.secondaryText)
                .multilineTextAlignment(.center)

            // Suggested thoughts based on trigger
            if let trigger = selectedTrigger,
               let reframe = CBTReframe.reframe(for: trigger) {
                Button {
                    automaticThought = reframe.automaticThought
                } label: {
                    Text("\"\(reframe.automaticThought)\"")
                        .font(MindfulFont.body())
                        .foregroundStyle(Color.MindfulTheme.primary)
                        .italic()
                        .padding(MindfulSpacing.md)
                        .frame(maxWidth: .infinity)
                        .background(Color.MindfulTheme.primary.opacity(0.05))
                        .clipShape(RoundedRectangle(cornerRadius: MindfulRadius.md))
                }
            }

            Text("or write your own:")
                .font(MindfulFont.caption())
                .foregroundStyle(Color.MindfulTheme.tertiaryText)

            TextField("What were you thinking?", text: $automaticThought, axis: .vertical)
                .textFieldStyle(MindfulTextFieldStyle())
                .lineLimit(2...4)

            MindfulButton(title: L10n.Onboarding.next) {
                withAnimation { currentStep = 2 }
            }
        }
    }

    // MARK: - Step 3: Reframe

    private var reframeStep: some View {
        VStack(spacing: MindfulSpacing.lg) {
            Text(L10n.CBT.reframe)
                .font(MindfulFont.body(18))
                .foregroundStyle(Color.MindfulTheme.secondaryText)

            if let trigger = selectedTrigger,
               let reframe = CBTReframe.reframe(for: trigger) {
                VStack(spacing: MindfulSpacing.md) {
                    Image(systemName: "lightbulb.fill")
                        .font(.title)
                        .foregroundStyle(Color.MindfulTheme.accent)

                    Text(reframe.reframe)
                        .font(MindfulFont.body(17))
                        .foregroundStyle(Color.MindfulTheme.darkText)
                        .multilineTextAlignment(.center)
                        .lineSpacing(4)
                }
                .padding(MindfulSpacing.lg)
                .background(Color.MindfulTheme.accent.opacity(0.08))
                .clipShape(RoundedRectangle(cornerRadius: MindfulRadius.lg))
            }

            MindfulButton(title: L10n.Onboarding.next) {
                withAnimation { currentStep = 3 }
            }
        }
    }

    // MARK: - Step 4: Choose

    private var chooseStep: some View {
        VStack(spacing: MindfulSpacing.lg) {
            Text(L10n.CBT.choose)
                .font(MindfulFont.body(18))
                .foregroundStyle(Color.MindfulTheme.secondaryText)

            VStack(spacing: MindfulSpacing.sm) {
                ForEach(session.step4Options) { action in
                    Button {
                        selectedAction = action
                        handleChoice(action)
                    } label: {
                        HStack(spacing: MindfulSpacing.md) {
                            Image(systemName: action.icon)
                                .foregroundStyle(
                                    action.type == .scrollAnyway
                                        ? Color.MindfulTheme.secondaryText
                                        : Color.MindfulTheme.primary
                                )
                                .frame(width: 24)

                            Text(action.text)
                                .font(MindfulFont.body())
                                .foregroundStyle(Color.MindfulTheme.darkText)

                            Spacer()
                        }
                        .padding(MindfulSpacing.md)
                        .background(Color.MindfulTheme.surface)
                        .clipShape(RoundedRectangle(cornerRadius: MindfulRadius.md))
                        .shadow(color: Color.MindfulTheme.cardShadow, radius: 2, x: 0, y: 1)
                    }
                }
            }
        }
    }

    private func handleChoice(_ action: CBTEngine.AlternativeAction) {
        if let trigger = selectedTrigger {
            switch action.type {
            case .scrollAnyway:
                onBypass()
            default:
                onComplete(trigger, automaticThought)
            }
        }
    }
}
