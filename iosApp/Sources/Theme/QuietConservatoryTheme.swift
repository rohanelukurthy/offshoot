import SwiftUI
import UIKit

/// Quiet Conservatory Light & Dark adaptive color palette.
/// Matches docs/product/decisions/decide-visual-design-system.md.
enum QuietConservatory {
    static let paper = Color.adaptive(lightHex: 0xF5F6F2, darkHex: 0x131816)
    static let card = Color.adaptive(lightHex: 0xFCFDFB, darkHex: 0x1B2220)
    static let cardTranslucent = Color.adaptive(
        lightHex: 0xFCFDFB,
        lightAlpha: 0.88,
        darkHex: 0x1B2220,
        darkAlpha: 0.88
    )
    static let cardBorder = Color.adaptive(lightHex: 0xE1E5DC, darkHex: 0x2A3531)
    static let cardBorderStrong = Color.adaptive(lightHex: 0xA4B0A4, darkHex: 0x4D615A)
    static let surfaceTint = Color.adaptive(lightHex: 0xE9EDE6, darkHex: 0x232D2A)
    static let primary = Color.adaptive(lightHex: 0x3D5A4C, darkHex: 0x8AB09E)
    static let onPrimary = Color.adaptive(lightHex: 0xF9FBF9, darkHex: 0x0F1613)
    static let accent = Color.adaptive(lightHex: 0x947B50, darkHex: 0xC4AD82)
    static let ink = Color.adaptive(lightHex: 0x1C2621, darkHex: 0xECF0EE)
    static let muted = Color.adaptive(lightHex: 0x5F6D66, darkHex: 0x95A49D)
    static let destructive = Color.adaptive(lightHex: 0xA64B3F, darkHex: 0xDF7E72)
}

extension Color {
    fileprivate static func adaptive(
        lightHex: UInt32,
        lightAlpha: CGFloat = 1.0,
        darkHex: UInt32,
        darkAlpha: CGFloat = 1.0
    ) -> Color {
        Color(
            uiColor: UIColor { traits in
                if traits.userInterfaceStyle == .dark {
                    return UIColor(hex: darkHex, alpha: darkAlpha)
                }
                return UIColor(hex: lightHex, alpha: lightAlpha)
            }
        )
    }
}

extension UIColor {
    fileprivate convenience init(hex: UInt32, alpha: CGFloat) {
        let red = CGFloat((hex >> 16) & 0xFF) / 255.0
        let green = CGFloat((hex >> 8) & 0xFF) / 255.0
        let blue = CGFloat(hex & 0xFF) / 255.0
        self.init(red: red, green: green, blue: blue, alpha: alpha)
    }
}
