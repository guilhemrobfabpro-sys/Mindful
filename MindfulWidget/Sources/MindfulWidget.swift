import WidgetKit
import SwiftUI

// MARK: - Timeline Provider

struct MindfulWidgetProvider: TimelineProvider {
    private let defaults = UserDefaults(suiteName: "group.com.mindful.app")

    func placeholder(in context: Context) -> MindfulWidgetEntry {
        MindfulWidgetEntry(date: Date(), streak: 7, minutesReclaimed: 45)
    }

    func getSnapshot(in context: Context, completion: @escaping (MindfulWidgetEntry) -> Void) {
        let entry = MindfulWidgetEntry(
            date: Date(),
            streak: defaults?.integer(forKey: "widget_streak") ?? 0,
            minutesReclaimed: defaults?.integer(forKey: "widget_minutes") ?? 0
        )
        completion(entry)
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<MindfulWidgetEntry>) -> Void) {
        let entry = MindfulWidgetEntry(
            date: Date(),
            streak: defaults?.integer(forKey: "widget_streak") ?? 0,
            minutesReclaimed: defaults?.integer(forKey: "widget_minutes") ?? 0
        )

        // Refresh every 15 minutes
        let nextUpdate = Calendar.current.date(byAdding: .minute, value: 15, to: Date())!
        let timeline = Timeline(entries: [entry], policy: .after(nextUpdate))
        completion(timeline)
    }
}

// MARK: - Entry

struct MindfulWidgetEntry: TimelineEntry {
    let date: Date
    let streak: Int
    let minutesReclaimed: Int
}

// MARK: - Small Widget View

struct MindfulWidgetSmallView: View {
    let entry: MindfulWidgetEntry

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Image(systemName: "brain.head.profile")
                    .font(.caption)
                    .foregroundStyle(Color(hex: "2A9D8F"))
                Text("Mindful")
                    .font(.system(size: 12, weight: .semibold, design: .rounded))
                    .foregroundStyle(Color(hex: "1A1A2E"))
            }

            Spacer()

            // Streak
            HStack(spacing: 4) {
                Image(systemName: "flame.fill")
                    .foregroundStyle(Color(hex: "F59E0B"))
                Text("\(entry.streak)")
                    .font(.system(size: 28, weight: .bold, design: .rounded))
                    .foregroundStyle(Color(hex: "1A1A2E"))
            }

            Text("day streak")
                .font(.system(size: 11))
                .foregroundStyle(Color(hex: "6B7280"))

            // Time reclaimed
            HStack(spacing: 4) {
                Image(systemName: "clock.arrow.circlepath")
                    .font(.system(size: 10))
                    .foregroundStyle(Color(hex: "10B981"))
                Text("\(entry.minutesReclaimed) min")
                    .font(.system(size: 12, weight: .medium))
                    .foregroundStyle(Color(hex: "6B7280"))
            }
        }
        .padding(12)
        .containerBackground(for: .widget) {
            Color(hex: "F9FAFB")
        }
    }
}

// MARK: - Medium Widget View

struct MindfulWidgetMediumView: View {
    let entry: MindfulWidgetEntry

    var body: some View {
        HStack(spacing: 16) {
            // Left: Streak & Stats
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Image(systemName: "brain.head.profile")
                        .font(.caption)
                        .foregroundStyle(Color(hex: "2A9D8F"))
                    Text("Mindful")
                        .font(.system(size: 14, weight: .semibold, design: .rounded))
                        .foregroundStyle(Color(hex: "1A1A2E"))
                }

                Spacer()

                HStack(spacing: 4) {
                    Image(systemName: "flame.fill")
                        .foregroundStyle(Color(hex: "F59E0B"))
                    Text("\(entry.streak)-day streak")
                        .font(.system(size: 16, weight: .bold, design: .rounded))
                        .foregroundStyle(Color(hex: "1A1A2E"))
                }

                HStack(spacing: 4) {
                    Image(systemName: "clock.arrow.circlepath")
                        .font(.system(size: 12))
                        .foregroundStyle(Color(hex: "10B981"))
                    Text("\(entry.minutesReclaimed) min reclaimed today")
                        .font(.system(size: 12))
                        .foregroundStyle(Color(hex: "6B7280"))
                }
            }

            Spacer()

            // Right: Quick action
            VStack {
                Spacer()
                Image(systemName: "wind")
                    .font(.title2)
                    .foregroundStyle(Color(hex: "2A9D8F"))
                Text("Breathe")
                    .font(.system(size: 11, weight: .medium))
                    .foregroundStyle(Color(hex: "2A9D8F"))
                Spacer()
            }
            .frame(width: 60)
            .background(Color(hex: "2A9D8F").opacity(0.1))
            .clipShape(RoundedRectangle(cornerRadius: 12))
        }
        .padding(12)
        .containerBackground(for: .widget) {
            Color(hex: "F9FAFB")
        }
    }
}

// MARK: - Widget Configuration

struct MindfulWidget: Widget {
    let kind: String = "MindfulWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: MindfulWidgetProvider()) { entry in
            switch WidgetFamily.systemSmall {
            default:
                MindfulWidgetSmallView(entry: entry)
            }
        }
        .configurationDisplayName("Mindful")
        .description("Track your streak and time reclaimed.")
        .supportedFamilies([.systemSmall, .systemMedium])
    }
}

// MARK: - Widget Bundle

@main
struct MindfulWidgetBundle: WidgetBundle {
    var body: some Widget {
        MindfulWidget()
    }
}

// MARK: - Color Extension for Widget

extension Color {
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let r = Double((int >> 16) & 0xFF) / 255
        let g = Double((int >> 8) & 0xFF) / 255
        let b = Double(int & 0xFF) / 255
        self.init(.sRGB, red: r, green: g, blue: b)
    }
}
