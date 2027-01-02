import SwiftUI

/// Botanical Editorial typography built on native New York (serif) + SF Pro (sans),
/// scaling automatically with Dynamic Type and Comfort View.
enum BotanicalTypography {
    static let screenTitle: Font = .system(.largeTitle, design: .serif, weight: .semibold)
    static let sectionTitle: Font = .system(.title2, design: .serif, weight: .semibold)
    static let cardTitle: Font = .system(.headline, design: .serif, weight: .semibold)
    static let species: Font = .system(.subheadline, design: .serif).italic()
    static let eyebrow: Font = .system(.footnote, design: .default, weight: .medium)
    static let body: Font = .system(.body, design: .default)
    static let caption: Font = .system(.caption, design: .default, weight: .medium)
    static let badge: Font = .system(.caption2, design: .default, weight: .semibold)
}

/// Reusable Quiet Conservatory card surface respecting Comfort View & Increase Contrast.
struct ConservatoryCardModifier: ViewModifier {
    @Environment(\.comfortStyle) private var comfort
    var padding: CGFloat?

    func body(content: Content) -> some View {
        content
            .padding(padding ?? comfort.cardPadding)
            .background(
                RoundedRectangle(cornerRadius: comfort.cardCornerRadius, style: .continuous)
                    .fill(comfort.cardBackground)
            )
            .overlay(
                RoundedRectangle(cornerRadius: comfort.cardCornerRadius, style: .continuous)
                    .strokeBorder(comfort.cardBorderColor, lineWidth: comfort.cardBorderWidth)
            )
    }
}

extension View {
    func conservatoryCard(padding: CGFloat? = nil) -> some View {
        modifier(ConservatoryCardModifier(padding: padding))
    }
}
