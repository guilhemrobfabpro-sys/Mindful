import SwiftUI

extension View {
    /// Apply Mindful card styling
    func mindfulCard() -> some View {
        self
            .padding(MindfulSpacing.md)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Color.MindfulTheme.surface)
            .clipShape(RoundedRectangle(cornerRadius: MindfulRadius.lg))
            .shadow(color: Color.MindfulTheme.cardShadow, radius: 8, x: 0, y: 2)
    }

    /// Conditionally apply a modifier
    @ViewBuilder
    func `if`<Content: View>(_ condition: Bool, transform: (Self) -> Content) -> some View {
        if condition {
            transform(self)
        } else {
            self
        }
    }

    /// Apply a shimmer loading effect
    func shimmer(isActive: Bool = true) -> some View {
        self.redacted(reason: isActive ? .placeholder : [])
    }
}
