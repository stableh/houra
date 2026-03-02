import SwiftUI

enum HouraColor {
    static let bgBase = Color(hex: 0x1C1A18)
    static let bgElevated = Color(hex: 0x2A2623)
    static let bgOverlay = Color(hex: 0x312D29, alpha: 0.94)

    static let textPrimary = Color(hex: 0xF4EFE6)
    static let textSecondary = Color(hex: 0xCCC4B8)
    static let textTertiary = Color(hex: 0x938A7E)

    static let accent = Color(hex: 0xC58C43)
    static let accentMuted = Color(hex: 0x8A6842)
    static let danger = Color(hex: 0xB45A4B)
    static let accentGlow = Color(hex: 0xC58C43, alpha: 0.28)
    static let dangerGlow = Color(hex: 0xB45A4B, alpha: 0.26)

    static let strokeSoft = Color(hex: 0x4A443E)
    static let divider = Color(hex: 0x3A3530)
}

extension View {
    func houraGlow(
        _ isActive: Bool,
        color: Color = HouraColor.accentGlow,
        radius: CGFloat = 7
    ) -> some View {
        shadow(color: isActive ? color : .clear, radius: radius, x: 0, y: 0)
    }
}
