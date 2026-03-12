import SwiftUI

// MARK: - Color Palette
// Calm Tech Design System: teal (#2A9D8F), off-white (#F9FAFB), warm dark (#1A1A2E)

extension Color {
    enum MindfulTheme {
        static let primary = Color(hex: "2A9D8F")       // Teal
        static let primaryLight = Color(hex: "3DB8A9")
        static let primaryDark = Color(hex: "1E7A6F")

        static let background = Color(hex: "F9FAFB")    // Off-white
        static let surface = Color.white
        static let surfaceSecondary = Color(hex: "F3F4F6")

        static let darkText = Color(hex: "1A1A2E")      // Warm dark
        static let secondaryText = Color(hex: "6B7280")
        static let tertiaryText = Color(hex: "9CA3AF")

        static let accent = Color(hex: "F59E0B")        // Warm amber
        static let success = Color(hex: "10B981")        // Green
        static let warning = Color(hex: "F59E0B")        // Amber
        static let error = Color(hex: "EF4444")          // Red

        static let breathingStart = Color(hex: "2A9D8F")
        static let breathingEnd = Color(hex: "6366F1")

        static let cardShadow = Color.black.opacity(0.06)
    }
}

extension Color {
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 6:
            (a, r, g, b) = (255, (int >> 16) & 0xFF, (int >> 8) & 0xFF, int & 0xFF)
        case 8:
            (a, r, g, b) = ((int >> 24) & 0xFF, (int >> 16) & 0xFF, (int >> 8) & 0xFF, int & 0xFF)
        default:
            (a, r, g, b) = (255, 0, 0, 0)
        }
        self.init(
            .sRGB,
            red: Double(r) / 255,
            green: Double(g) / 255,
            blue: Double(b) / 255,
            opacity: Double(a) / 255
        )
    }
}

// MARK: - Typography

enum MindfulFont {
    static func title(_ size: CGFloat = 28) -> Font {
        .system(size: size, weight: .bold, design: .rounded)
    }

    static func heading(_ size: CGFloat = 22) -> Font {
        .system(size: size, weight: .semibold, design: .rounded)
    }

    static func body(_ size: CGFloat = 16) -> Font {
        .system(size: size, weight: .regular, design: .default)
    }

    static func bodyMedium(_ size: CGFloat = 16) -> Font {
        .system(size: size, weight: .medium, design: .default)
    }

    static func caption(_ size: CGFloat = 13) -> Font {
        .system(size: size, weight: .regular, design: .default)
    }

    static func label(_ size: CGFloat = 14) -> Font {
        .system(size: size, weight: .medium, design: .default)
    }
}

// MARK: - Spacing

enum MindfulSpacing {
    static let xs: CGFloat = 4
    static let sm: CGFloat = 8
    static let md: CGFloat = 16
    static let lg: CGFloat = 24
    static let xl: CGFloat = 32
    static let xxl: CGFloat = 48
}

// MARK: - Corner Radius

enum MindfulRadius {
    static let sm: CGFloat = 8
    static let md: CGFloat = 12
    static let lg: CGFloat = 16
    static let xl: CGFloat = 24
    static let full: CGFloat = 999
}
