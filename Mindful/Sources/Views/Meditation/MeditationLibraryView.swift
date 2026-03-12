import SwiftUI

struct MeditationLibraryView: View {
    @EnvironmentObject var subscriptionService: SubscriptionService
    @State private var selectedTrack: MeditationTrack?
    @State private var selectedCategory: MeditationTrack.Category?

    private var tracks: [MeditationTrack] {
        let all = MeditationTrack.mvpLibrary
        if let category = selectedCategory {
            return all.filter { $0.category == category }
        }
        return all
    }

    private var availableTracks: [MeditationTrack] {
        if subscriptionService.canAccessAllMeditations {
            return tracks
        }
        return tracks.filter { $0.tier == .free }
    }

    private var lockedTracks: [MeditationTrack] {
        if subscriptionService.canAccessAllMeditations {
            return []
        }
        return tracks.filter { $0.tier == .premium }
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: MindfulSpacing.lg) {
                    // Category Filter
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: MindfulSpacing.sm) {
                            CategoryChip(
                                title: "All",
                                isSelected: selectedCategory == nil
                            ) {
                                selectedCategory = nil
                            }

                            ForEach(categories, id: \.self) { category in
                                CategoryChip(
                                    title: category.displayName,
                                    isSelected: selectedCategory == category
                                ) {
                                    selectedCategory = category
                                }
                            }
                        }
                        .padding(.horizontal, MindfulSpacing.lg)
                    }

                    // Available Tracks
                    LazyVStack(spacing: MindfulSpacing.md) {
                        ForEach(availableTracks, id: \.id) { track in
                            MeditationCard(track: track) {
                                selectedTrack = track
                            }
                        }
                    }
                    .padding(.horizontal, MindfulSpacing.lg)

                    // Locked (Premium) Tracks
                    if !lockedTracks.isEmpty {
                        VStack(alignment: .leading, spacing: MindfulSpacing.md) {
                            HStack {
                                Image(systemName: "lock.fill")
                                    .foregroundStyle(Color.MindfulTheme.accent)
                                Text("Premium")
                                    .font(MindfulFont.bodyMedium())
                                    .foregroundStyle(Color.MindfulTheme.darkText)
                            }
                            .padding(.horizontal, MindfulSpacing.lg)

                            LazyVStack(spacing: MindfulSpacing.md) {
                                ForEach(lockedTracks, id: \.id) { track in
                                    MeditationCard(track: track, isLocked: true) {
                                        // Show premium upsell
                                    }
                                }
                            }
                            .padding(.horizontal, MindfulSpacing.lg)
                        }
                    }

                    Spacer(minLength: MindfulSpacing.xxl)
                }
                .padding(.top, MindfulSpacing.md)
            }
            .background(Color.MindfulTheme.background)
            .navigationTitle(L10n.Meditation.title)
            .sheet(item: $selectedTrack) { track in
                MeditationPlayerView(track: track) {
                    selectedTrack = nil
                }
            }
        }
    }

    private var categories: [MeditationTrack.Category] {
        Array(Set(MeditationTrack.mvpLibrary.map(\.category))).sorted { $0.rawValue < $1.rawValue }
    }
}

// MARK: - Meditation Card

struct MeditationCard: View {
    let track: MeditationTrack
    var isLocked: Bool = false
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: MindfulSpacing.md) {
                // Icon with gradient background
                ZStack {
                    RoundedRectangle(cornerRadius: MindfulRadius.md)
                        .fill(
                            LinearGradient(
                                colors: track.gradientColors.map { Color(hex: $0) },
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .frame(width: 56, height: 56)

                    Image(systemName: track.iconName)
                        .font(.title3)
                        .foregroundStyle(.white)
                }

                VStack(alignment: .leading, spacing: 4) {
                    Text(NSLocalizedString(track.localizedTitleKey, comment: ""))
                        .font(MindfulFont.bodyMedium())
                        .foregroundStyle(Color.MindfulTheme.darkText)

                    Text("\(track.durationMinutes) min")
                        .font(MindfulFont.caption())
                        .foregroundStyle(Color.MindfulTheme.secondaryText)
                }

                Spacer()

                if isLocked {
                    Image(systemName: "lock.fill")
                        .foregroundStyle(Color.MindfulTheme.tertiaryText)
                } else {
                    Image(systemName: "play.circle.fill")
                        .font(.title2)
                        .foregroundStyle(Color.MindfulTheme.primary)
                }
            }
            .padding(MindfulSpacing.md)
            .background(Color.MindfulTheme.surface)
            .clipShape(RoundedRectangle(cornerRadius: MindfulRadius.lg))
            .shadow(color: Color.MindfulTheme.cardShadow, radius: 4, x: 0, y: 1)
            .opacity(isLocked ? 0.6 : 1)
        }
        .disabled(isLocked)
    }
}

// MARK: - Category Chip

struct CategoryChip: View {
    let title: String
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(MindfulFont.label())
                .foregroundStyle(isSelected ? .white : Color.MindfulTheme.secondaryText)
                .padding(.horizontal, MindfulSpacing.md)
                .padding(.vertical, MindfulSpacing.sm)
                .background(isSelected ? Color.MindfulTheme.primary : Color.MindfulTheme.surface)
                .clipShape(Capsule())
                .shadow(color: Color.MindfulTheme.cardShadow, radius: isSelected ? 0 : 2, x: 0, y: 1)
        }
    }
}

// MARK: - Category Display Names

extension MeditationTrack.Category {
    var displayName: String {
        switch self {
        case .breathing: return "Breathing"
        case .grounding: return "Grounding"
        case .bodyScan: return "Body Scan"
        case .urgeSurfing: return "Urge Surfing"
        case .intention: return "Intention"
        case .studyFocus: return "Study Focus"
        case .sleep: return "Sleep"
        }
    }
}

// MARK: - Identifiable for sheet

extension MeditationTrack: Identifiable {}
