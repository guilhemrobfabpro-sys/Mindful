import SwiftUI

/// Emergency Kit — Accessible at all times via floating button
struct EmergencyKitView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var showBreathing = false
    @State private var showGrounding = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: MindfulSpacing.lg) {
                    // Header
                    VStack(spacing: MindfulSpacing.md) {
                        Image(systemName: "cross.circle.fill")
                            .font(.system(size: 48))
                            .foregroundStyle(Color.MindfulTheme.error)

                        Text(L10n.Emergency.title)
                            .font(MindfulFont.title())
                            .foregroundStyle(Color.MindfulTheme.darkText)

                        Text("You're safe. Take what you need.")
                            .font(MindfulFont.body())
                            .foregroundStyle(Color.MindfulTheme.secondaryText)
                    }
                    .padding(.top, MindfulSpacing.lg)

                    // Anchor Breathing (always available offline)
                    EmergencyAction(
                        icon: "wind",
                        title: L10n.Emergency.breathing,
                        subtitle: "90-second guided 4-7-8 breathing",
                        color: Color.MindfulTheme.primary
                    ) {
                        showBreathing = true
                    }

                    // Grounding Exercise
                    EmergencyAction(
                        icon: "hand.raised.fill",
                        title: L10n.Emergency.grounding,
                        subtitle: "5-4-3-2-1 sensory exercise",
                        color: Color(hex: "6366F1")
                    ) {
                        showGrounding = true
                    }

                    // Support Contacts
                    EmergencySection(title: L10n.Emergency.contacts) {
                        VStack(spacing: MindfulSpacing.sm) {
                            EmergencyContactRow(name: "Add a trusted person", icon: "plus.circle.fill")
                            Text("Pre-add up to 3 trusted people to quick-call in moments of need.")
                                .font(MindfulFont.caption())
                                .foregroundStyle(Color.MindfulTheme.tertiaryText)
                        }
                    }

                    // Mental Health Resources
                    EmergencySection(title: L10n.Emergency.resources) {
                        VStack(spacing: MindfulSpacing.sm) {
                            CrisisLineRow(
                                name: "Samaritans (UK/IE)",
                                number: "116 123",
                                flag: "🇬🇧"
                            )
                            CrisisLineRow(
                                name: "Numéro National Prévention Suicide (FR)",
                                number: "3114",
                                flag: "🇫🇷"
                            )
                            CrisisLineRow(
                                name: "988 Suicide & Crisis Lifeline (US)",
                                number: "988",
                                flag: "🇺🇸"
                            )
                            CrisisLineRow(
                                name: "Crisis Text Line",
                                number: "Text HOME to 741741",
                                flag: "💬"
                            )
                        }
                    }

                    Spacer(minLength: MindfulSpacing.xxl)
                }
                .padding(.horizontal, MindfulSpacing.lg)
            }
            .background(Color.MindfulTheme.background)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") { dismiss() }
                        .foregroundStyle(Color.MindfulTheme.primary)
                }
            }
            .sheet(isPresented: $showBreathing) {
                MeditationPlayerView(track: MeditationTrack.mvpLibrary[0]) {
                    showBreathing = false
                }
            }
            .sheet(isPresented: $showGrounding) {
                MeditationPlayerView(track: MeditationTrack.mvpLibrary[1]) {
                    showGrounding = false
                }
            }
        }
    }
}

// MARK: - Emergency Components

struct EmergencyAction: View {
    let icon: String
    let title: String
    let subtitle: String
    let color: Color
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: MindfulSpacing.md) {
                ZStack {
                    RoundedRectangle(cornerRadius: MindfulRadius.md)
                        .fill(color.opacity(0.15))
                        .frame(width: 56, height: 56)
                    Image(systemName: icon)
                        .font(.title2)
                        .foregroundStyle(color)
                }

                VStack(alignment: .leading, spacing: 4) {
                    Text(title)
                        .font(MindfulFont.bodyMedium())
                        .foregroundStyle(Color.MindfulTheme.darkText)
                    Text(subtitle)
                        .font(MindfulFont.caption())
                        .foregroundStyle(Color.MindfulTheme.secondaryText)
                }

                Spacer()

                Image(systemName: "chevron.right")
                    .foregroundStyle(Color.MindfulTheme.tertiaryText)
            }
            .padding(MindfulSpacing.md)
            .background(Color.MindfulTheme.surface)
            .clipShape(RoundedRectangle(cornerRadius: MindfulRadius.lg))
            .shadow(color: Color.MindfulTheme.cardShadow, radius: 6, x: 0, y: 2)
        }
    }
}

struct EmergencySection: View {
    let title: String
    @ViewBuilder let content: () -> some View

    var body: some View {
        VStack(alignment: .leading, spacing: MindfulSpacing.md) {
            Text(title)
                .font(MindfulFont.bodyMedium())
                .foregroundStyle(Color.MindfulTheme.darkText)

            content()
                .padding(MindfulSpacing.md)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(Color.MindfulTheme.surface)
                .clipShape(RoundedRectangle(cornerRadius: MindfulRadius.lg))
                .shadow(color: Color.MindfulTheme.cardShadow, radius: 4, x: 0, y: 1)
        }
    }
}

struct EmergencyContactRow: View {
    let name: String
    let icon: String

    var body: some View {
        HStack {
            Image(systemName: icon)
                .foregroundStyle(Color.MindfulTheme.primary)
            Text(name)
                .font(MindfulFont.body())
                .foregroundStyle(Color.MindfulTheme.darkText)
            Spacer()
        }
    }
}

struct CrisisLineRow: View {
    let name: String
    let number: String
    let flag: String

    var body: some View {
        Button {
            if let url = URL(string: "tel://\(number.replacingOccurrences(of: " ", with: ""))") {
                UIApplication.shared.open(url)
            }
        } label: {
            HStack(spacing: MindfulSpacing.md) {
                Text(flag)
                    .font(.title3)

                VStack(alignment: .leading, spacing: 2) {
                    Text(name)
                        .font(MindfulFont.label())
                        .foregroundStyle(Color.MindfulTheme.darkText)
                    Text(number)
                        .font(MindfulFont.bodyMedium())
                        .foregroundStyle(Color.MindfulTheme.primary)
                }

                Spacer()

                Image(systemName: "phone.fill")
                    .foregroundStyle(Color.MindfulTheme.success)
            }
        }
    }
}
