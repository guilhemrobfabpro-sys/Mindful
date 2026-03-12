import SwiftUI

struct PsychographicView: View {
    @ObservedObject var viewModel: OnboardingViewModel

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: MindfulSpacing.xl) {
                // Header
                VStack(alignment: .leading, spacing: MindfulSpacing.sm) {
                    Text(L10n.Onboarding.Profile.title)
                        .font(MindfulFont.title())
                        .foregroundStyle(Color.MindfulTheme.darkText)

                    Text(L10n.Onboarding.Profile.subtitle)
                        .font(MindfulFont.body())
                        .foregroundStyle(Color.MindfulTheme.secondaryText)
                }
                .padding(.top, MindfulSpacing.lg)

                // Q1: Situation
                VStack(alignment: .leading, spacing: MindfulSpacing.md) {
                    Text(L10n.Onboarding.Profile.situation)
                        .font(MindfulFont.bodyMedium())
                        .foregroundStyle(Color.MindfulTheme.darkText)

                    FlowLayout(spacing: MindfulSpacing.sm) {
                        ForEach([UserProfile.PersonaType.student, .working, .both, .other], id: \.self) { type in
                            SelectionChip(
                                title: type.displayName,
                                isSelected: viewModel.situation == type
                            ) {
                                viewModel.situation = type
                            }
                        }
                    }
                }

                // Q2: Motivations (multi-select)
                VStack(alignment: .leading, spacing: MindfulSpacing.md) {
                    Text(L10n.Onboarding.Profile.motivation)
                        .font(MindfulFont.bodyMedium())
                        .foregroundStyle(Color.MindfulTheme.darkText)

                    VStack(spacing: MindfulSpacing.sm) {
                        ForEach(TriggerProfile.Motivation.allCases, id: \.self) { motivation in
                            MultiSelectRow(
                                title: motivation.displayKey,
                                isSelected: viewModel.motivations.contains(motivation)
                            ) {
                                if viewModel.motivations.contains(motivation) {
                                    viewModel.motivations.remove(motivation)
                                } else {
                                    viewModel.motivations.insert(motivation)
                                }
                            }
                        }
                    }
                }

                // Q3: Top Apps (multi-select with icons)
                VStack(alignment: .leading, spacing: MindfulSpacing.md) {
                    Text(L10n.Onboarding.Profile.apps)
                        .font(MindfulFont.bodyMedium())
                        .foregroundStyle(Color.MindfulTheme.darkText)

                    LazyVGrid(columns: [
                        GridItem(.flexible()),
                        GridItem(.flexible()),
                        GridItem(.flexible())
                    ], spacing: MindfulSpacing.md) {
                        ForEach(TriggerProfile.MonitoredApp.allCases, id: \.self) { app in
                            AppSelectionCard(
                                app: app,
                                isSelected: viewModel.topApps.contains(app)
                            ) {
                                if viewModel.topApps.contains(app) {
                                    viewModel.topApps.remove(app)
                                } else {
                                    viewModel.topApps.insert(app)
                                }
                            }
                        }
                    }
                }

                // Next Button
                MindfulButton(
                    title: L10n.Onboarding.next,
                    isDisabled: !viewModel.canProceedFromProfile
                ) {
                    viewModel.nextStep()
                }

                Spacer(minLength: MindfulSpacing.xl)
            }
            .padding(.horizontal, MindfulSpacing.lg)
        }
    }
}

// MARK: - Helper Views

struct MultiSelectRow: View {
    let title: String
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack {
                Image(systemName: isSelected ? "checkmark.circle.fill" : "circle")
                    .foregroundStyle(isSelected ? Color.MindfulTheme.primary : Color.MindfulTheme.tertiaryText)
                    .font(.title3)

                Text(title)
                    .font(MindfulFont.body())
                    .foregroundStyle(Color.MindfulTheme.darkText)

                Spacer()
            }
            .padding(MindfulSpacing.md)
            .background(isSelected ? Color.MindfulTheme.primary.opacity(0.05) : Color.MindfulTheme.surface)
            .clipShape(RoundedRectangle(cornerRadius: MindfulRadius.md))
            .overlay {
                RoundedRectangle(cornerRadius: MindfulRadius.md)
                    .stroke(isSelected ? Color.MindfulTheme.primary.opacity(0.3) : Color.MindfulTheme.surfaceSecondary, lineWidth: 1)
            }
        }
    }
}

struct AppSelectionCard: View {
    let app: TriggerProfile.MonitoredApp
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(spacing: MindfulSpacing.sm) {
                Image(systemName: app.iconName)
                    .font(.title2)
                    .foregroundStyle(isSelected ? Color.MindfulTheme.primary : Color.MindfulTheme.secondaryText)

                Text(app.displayName)
                    .font(MindfulFont.caption())
                    .foregroundStyle(Color.MindfulTheme.darkText)
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, MindfulSpacing.md)
            .background(isSelected ? Color.MindfulTheme.primary.opacity(0.08) : Color.MindfulTheme.surface)
            .clipShape(RoundedRectangle(cornerRadius: MindfulRadius.md))
            .overlay {
                RoundedRectangle(cornerRadius: MindfulRadius.md)
                    .stroke(isSelected ? Color.MindfulTheme.primary : Color.MindfulTheme.surfaceSecondary, lineWidth: 1.5)
            }
        }
    }
}

// MARK: - Flow Layout

struct FlowLayout: Layout {
    var spacing: CGFloat = 8

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let result = layout(proposal: proposal, subviews: subviews)
        return result.size
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        let result = layout(proposal: proposal, subviews: subviews)
        for (index, subview) in subviews.enumerated() {
            subview.place(at: CGPoint(x: bounds.minX + result.positions[index].x, y: bounds.minY + result.positions[index].y), proposal: .unspecified)
        }
    }

    private func layout(proposal: ProposedViewSize, subviews: Subviews) -> (size: CGSize, positions: [CGPoint]) {
        let maxWidth = proposal.width ?? .infinity
        var positions: [CGPoint] = []
        var currentX: CGFloat = 0
        var currentY: CGFloat = 0
        var lineHeight: CGFloat = 0

        for subview in subviews {
            let size = subview.sizeThatFits(.unspecified)
            if currentX + size.width > maxWidth && currentX > 0 {
                currentX = 0
                currentY += lineHeight + spacing
                lineHeight = 0
            }
            positions.append(CGPoint(x: currentX, y: currentY))
            lineHeight = max(lineHeight, size.height)
            currentX += size.width + spacing
        }

        return (CGSize(width: maxWidth, height: currentY + lineHeight), positions)
    }
}

// MARK: - PersonaType Display

extension UserProfile.PersonaType {
    var displayName: String {
        switch self {
        case .student: return "Student"
        case .working: return "Working"
        case .both: return "Both"
        case .other: return "Other"
        }
    }
}
