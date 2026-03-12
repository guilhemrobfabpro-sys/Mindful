import SwiftUI

/// Level 1 — Nudge: 3-second overlay asking "Is this intentional?"
struct NudgeOverlayView: View {
    let onContinue: () -> Void
    let onDoSomethingElse: () -> Void

    @State private var opacity: Double = 0

    var body: some View {
        ZStack {
            // Dimmed background
            Color.black.opacity(0.3)
                .ignoresSafeArea()

            VStack(spacing: MindfulSpacing.xl) {
                Spacer()

                // Icon
                Image(systemName: "leaf.fill")
                    .font(.system(size: 48))
                    .foregroundStyle(Color.MindfulTheme.primary)

                // Title
                Text(L10n.Friction.nudgeTitle)
                    .font(MindfulFont.title())
                    .foregroundStyle(.white)

                // Message
                Text(L10n.Friction.nudgeMessage)
                    .font(MindfulFont.body(18))
                    .foregroundStyle(.white.opacity(0.8))

                Spacer()

                // Buttons
                VStack(spacing: MindfulSpacing.md) {
                    Button {
                        onDoSomethingElse()
                    } label: {
                        Text(L10n.Friction.doSomethingElse)
                            .font(MindfulFont.bodyMedium())
                            .foregroundStyle(.white)
                            .frame(maxWidth: .infinity)
                            .frame(height: 52)
                            .background(Color.MindfulTheme.primary)
                            .clipShape(RoundedRectangle(cornerRadius: MindfulRadius.md))
                    }

                    Button {
                        onContinue()
                    } label: {
                        Text(L10n.Friction.continueAnyway)
                            .font(MindfulFont.label())
                            .foregroundStyle(.white.opacity(0.6))
                    }
                }
                .padding(.horizontal, MindfulSpacing.lg)
                .padding(.bottom, MindfulSpacing.xxl)
            }
        }
        .opacity(opacity)
        .onAppear {
            withAnimation(.easeIn(duration: 0.3)) {
                opacity = 1
            }
        }
    }
}
