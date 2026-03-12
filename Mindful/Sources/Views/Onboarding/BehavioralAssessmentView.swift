import SwiftUI

struct BehavioralAssessmentView: View {
    @ObservedObject var viewModel: OnboardingViewModel

    private let scaleOptions = ["Rarely", "Sometimes", "Often"]

    private var statements: [(String, Binding<Int>)] {
        [
            ("I open my phone without really knowing why.", $viewModel.unknownOpen),
            ("I scroll to avoid something I should be doing.", $viewModel.avoidanceScroll),
            ("I feel worse after a long scroll session.", $viewModel.postScrollGuilt),
            ("I check my phone within 5 minutes of waking up.", $viewModel.morningCheck),
            ("I lose track of time when I'm on my phone.", $viewModel.timeLost),
            ("I feel anxious if I haven't checked my phone recently.", $viewModel.phoneAnxiety)
        ]
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: MindfulSpacing.xl) {
                // Header
                VStack(alignment: .leading, spacing: MindfulSpacing.sm) {
                    Text(L10n.Onboarding.Assessment.title)
                        .font(MindfulFont.title())
                        .foregroundStyle(Color.MindfulTheme.darkText)

                    Text(L10n.Onboarding.Assessment.subtitle)
                        .font(MindfulFont.body())
                        .foregroundStyle(Color.MindfulTheme.secondaryText)
                }
                .padding(.top, MindfulSpacing.lg)

                // Assessment Statements
                VStack(spacing: MindfulSpacing.lg) {
                    ForEach(Array(statements.enumerated()), id: \.offset) { index, statement in
                        AssessmentItem(
                            number: index + 1,
                            statement: statement.0,
                            options: scaleOptions,
                            selectedIndex: statement.1
                        )
                    }
                }

                // Next Button
                MindfulButton(title: L10n.Onboarding.next) {
                    viewModel.nextStep()
                }

                Spacer(minLength: MindfulSpacing.xl)
            }
            .padding(.horizontal, MindfulSpacing.lg)
        }
    }
}

struct AssessmentItem: View {
    let number: Int
    let statement: String
    let options: [String]
    @Binding var selectedIndex: Int

    var body: some View {
        VStack(alignment: .leading, spacing: MindfulSpacing.md) {
            Text(statement)
                .font(MindfulFont.body())
                .foregroundStyle(Color.MindfulTheme.darkText)
                .fixedSize(horizontal: false, vertical: true)

            ScaleSelector(options: options, selectedIndex: $selectedIndex)
        }
        .padding(MindfulSpacing.md)
        .background(Color.MindfulTheme.surface)
        .clipShape(RoundedRectangle(cornerRadius: MindfulRadius.md))
        .shadow(color: Color.MindfulTheme.cardShadow, radius: 4, x: 0, y: 1)
    }
}
