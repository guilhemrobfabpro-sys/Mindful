import SwiftUI

// MARK: - Primary Button

struct MindfulButton: View {
    let title: String
    var style: ButtonStyle = .primary
    var isLoading: Bool = false
    var isDisabled: Bool = false
    let action: () -> Void

    enum ButtonStyle {
        case primary
        case secondary
        case outline
        case ghost
    }

    var body: some View {
        Button(action: action) {
            Group {
                if isLoading {
                    ProgressView()
                        .tint(style == .primary ? .white : Color.MindfulTheme.primary)
                } else {
                    Text(title)
                        .font(MindfulFont.bodyMedium())
                }
            }
            .frame(maxWidth: .infinity)
            .frame(height: 52)
            .background(backgroundColor)
            .foregroundStyle(foregroundColor)
            .clipShape(RoundedRectangle(cornerRadius: MindfulRadius.md))
            .overlay {
                if style == .outline {
                    RoundedRectangle(cornerRadius: MindfulRadius.md)
                        .stroke(Color.MindfulTheme.primary, lineWidth: 1.5)
                }
            }
        }
        .disabled(isDisabled || isLoading)
        .opacity(isDisabled ? 0.5 : 1)
    }

    private var backgroundColor: Color {
        switch style {
        case .primary: Color.MindfulTheme.primary
        case .secondary: Color.MindfulTheme.primary.opacity(0.1)
        case .outline: .clear
        case .ghost: .clear
        }
    }

    private var foregroundColor: Color {
        switch style {
        case .primary: .white
        case .secondary, .outline, .ghost: Color.MindfulTheme.primary
        }
    }
}

// MARK: - Card

struct MindfulCard<Content: View>: View {
    var padding: CGFloat = MindfulSpacing.md
    @ViewBuilder let content: () -> Content

    var body: some View {
        VStack(alignment: .leading, spacing: MindfulSpacing.sm) {
            content()
        }
        .padding(padding)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.MindfulTheme.surface)
        .clipShape(RoundedRectangle(cornerRadius: MindfulRadius.lg))
        .shadow(color: Color.MindfulTheme.cardShadow, radius: 8, x: 0, y: 2)
    }
}

// MARK: - Stat Card

struct StatCard: View {
    let title: String
    let value: String
    let icon: String
    var color: Color = Color.MindfulTheme.primary

    var body: some View {
        VStack(alignment: .leading, spacing: MindfulSpacing.sm) {
            HStack(spacing: MindfulSpacing.xs) {
                Image(systemName: icon)
                    .font(.caption)
                    .foregroundStyle(color)
                Text(title)
                    .font(MindfulFont.caption())
                    .foregroundStyle(Color.MindfulTheme.secondaryText)
            }

            Text(value)
                .font(MindfulFont.heading(24))
                .foregroundStyle(Color.MindfulTheme.darkText)
        }
        .padding(MindfulSpacing.md)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.MindfulTheme.surface)
        .clipShape(RoundedRectangle(cornerRadius: MindfulRadius.md))
        .shadow(color: Color.MindfulTheme.cardShadow, radius: 6, x: 0, y: 2)
    }
}

// MARK: - Progress Ring

struct ProgressRing: View {
    let progress: Double
    var size: CGFloat = 60
    var lineWidth: CGFloat = 6
    var color: Color = Color.MindfulTheme.primary

    var body: some View {
        ZStack {
            Circle()
                .stroke(color.opacity(0.15), lineWidth: lineWidth)

            Circle()
                .trim(from: 0, to: min(progress, 1.0))
                .stroke(color, style: StrokeStyle(lineWidth: lineWidth, lineCap: .round))
                .rotationEffect(.degrees(-90))
                .animation(.easeInOut(duration: 0.6), value: progress)
        }
        .frame(width: size, height: size)
    }
}

// MARK: - Breathing Animation

struct BreathingCircle: View {
    @Binding var isAnimating: Bool
    var size: CGFloat = 200

    @State private var scale: CGFloat = 0.6
    @State private var opacity: Double = 0.3

    var body: some View {
        ZStack {
            ForEach(0..<3) { i in
                Circle()
                    .fill(
                        RadialGradient(
                            colors: [
                                Color.MindfulTheme.breathingStart.opacity(0.4 - Double(i) * 0.1),
                                Color.MindfulTheme.breathingEnd.opacity(0.1)
                            ],
                            center: .center,
                            startRadius: 0,
                            endRadius: size / 2
                        )
                    )
                    .frame(width: size + CGFloat(i * 30), height: size + CGFloat(i * 30))
                    .scaleEffect(scale)
                    .opacity(opacity)
            }

            Circle()
                .fill(Color.MindfulTheme.primary.opacity(0.8))
                .frame(width: size * 0.3, height: size * 0.3)
                .scaleEffect(scale)
        }
        .onChange(of: isAnimating) { _, animating in
            if animating {
                startBreathingCycle()
            }
        }
        .onAppear {
            if isAnimating {
                startBreathingCycle()
            }
        }
    }

    private func startBreathingCycle() {
        guard isAnimating else { return }
        // Inhale: 4 seconds
        withAnimation(.easeInOut(duration: 4)) {
            scale = 1.0
            opacity = 0.8
        }
        // Hold: 7 seconds, then exhale: 8 seconds
        DispatchQueue.main.asyncAfter(deadline: .now() + 4) {
            guard isAnimating else { return }
            DispatchQueue.main.asyncAfter(deadline: .now() + 7) {
                guard isAnimating else { return }
                withAnimation(.easeInOut(duration: 8)) {
                    scale = 0.6
                    opacity = 0.3
                }
                DispatchQueue.main.asyncAfter(deadline: .now() + 8) {
                    startBreathingCycle()
                }
            }
        }
    }
}

// MARK: - Selection Chip

struct SelectionChip: View {
    let title: String
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(MindfulFont.label())
                .foregroundStyle(isSelected ? .white : Color.MindfulTheme.darkText)
                .padding(.horizontal, MindfulSpacing.md)
                .padding(.vertical, MindfulSpacing.sm + 2)
                .background(isSelected ? Color.MindfulTheme.primary : Color.MindfulTheme.surfaceSecondary)
                .clipShape(Capsule())
        }
    }
}

// MARK: - Scale Selector

struct ScaleSelector: View {
    let options: [String]
    @Binding var selectedIndex: Int

    var body: some View {
        HStack(spacing: MindfulSpacing.sm) {
            ForEach(0..<options.count, id: \.self) { index in
                Button {
                    withAnimation(.easeInOut(duration: 0.2)) {
                        selectedIndex = index
                    }
                } label: {
                    Text(options[index])
                        .font(MindfulFont.caption())
                        .foregroundStyle(selectedIndex == index ? .white : Color.MindfulTheme.secondaryText)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, MindfulSpacing.sm)
                        .background(selectedIndex == index ? Color.MindfulTheme.primary : Color.MindfulTheme.surfaceSecondary)
                        .clipShape(RoundedRectangle(cornerRadius: MindfulRadius.sm))
                }
            }
        }
    }
}

// MARK: - Streak Badge

struct StreakBadge: View {
    let count: Int

    var body: some View {
        HStack(spacing: 4) {
            Image(systemName: "flame.fill")
                .foregroundStyle(Color.MindfulTheme.accent)
            Text("\(count)")
                .font(MindfulFont.bodyMedium())
                .foregroundStyle(Color.MindfulTheme.darkText)
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 6)
        .background(Color.MindfulTheme.accent.opacity(0.1))
        .clipShape(Capsule())
    }
}
