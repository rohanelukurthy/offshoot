import SwiftUI

/// Combines automatic OS accessibility signals (Dynamic Type, Increase Contrast,
/// Reduce Transparency, Bold Text) with the optional in-app Comfort View setting.
struct ComfortStyle: Equatable, Sendable {
    let comfortViewEnabled: Bool
    let osAccessibilityEnhanced: Bool
    let prefersSolidSurfaces: Bool

    var isEnhanced: Bool {
        comfortViewEnabled || osAccessibilityEnhanced
    }

    var cardBackground: Color {
        prefersSolidSurfaces ? QuietConservatory.card : QuietConservatory.cardTranslucent
    }

    var cardBorderColor: Color {
        isEnhanced ? QuietConservatory.cardBorderStrong : QuietConservatory.cardBorder
    }

    var cardBorderWidth: CGFloat {
        isEnhanced ? 1.5 : 1.0
    }

    var minTapHeight: CGFloat {
        isEnhanced ? 52 : 44
    }

    var cardPadding: CGFloat {
        isEnhanced ? 16 : 14
    }

    var cardCornerRadius: CGFloat {
        isEnhanced ? 18 : 16
    }

    var watermarkOpacity: Double {
        prefersSolidSurfaces ? 0.05 : 0.09
    }

    static let standard = ComfortStyle(
        comfortViewEnabled: false,
        osAccessibilityEnhanced: false,
        prefersSolidSurfaces: false
    )

    static func resolve(
        comfortViewEnabled: Bool,
        dynamicTypeSize: DynamicTypeSize,
        colorSchemeContrast: ColorSchemeContrast,
        reduceTransparency: Bool,
        legibilityWeight: LegibilityWeight?
    ) -> ComfortStyle {
        let osEnhanced =
            dynamicTypeSize.isAccessibilitySize
            || dynamicTypeSize >= .xxLarge
            || colorSchemeContrast == .increased
            || legibilityWeight == .bold
        let solidSurfaces =
            comfortViewEnabled
            || reduceTransparency
            || colorSchemeContrast == .increased
        return ComfortStyle(
            comfortViewEnabled: comfortViewEnabled,
            osAccessibilityEnhanced: osEnhanced,
            prefersSolidSurfaces: solidSurfaces
        )
    }
}

private struct ComfortStyleKey: EnvironmentKey {
    static let defaultValue: ComfortStyle = .standard
}

private struct SaveToPhotosKey: EnvironmentKey {
    static let defaultValue: Bool = false
}

extension EnvironmentValues {
    var comfortStyle: ComfortStyle {
        get { self[ComfortStyleKey.self] }
        set { self[ComfortStyleKey.self] = newValue }
    }

    var saveToPhotosEnabled: Bool {
        get { self[SaveToPhotosKey.self] }
        set { self[SaveToPhotosKey.self] = newValue }
    }
}

extension DynamicTypeSize {
    /// Gently boosts smaller Dynamic Type sizes when Comfort View is enabled
    /// while preserving users' larger OS accessibility sizes.
    func bumpedForComfortView(_ enabled: Bool) -> DynamicTypeSize {
        guard enabled else { return self }
        switch self {
        case .xSmall, .small, .medium:
            return .xLarge
        case .large:
            return .xxLarge
        case .xLarge:
            return .xxxLarge
        default:
            return self
        }
    }
}
