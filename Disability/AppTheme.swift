import SwiftUI

extension Color {
    init(hex: UInt32) {
        self.init(
            .sRGB,
            red: Double((hex >> 16) & 0xFF) / 255,
            green: Double((hex >> 8) & 0xFF) / 255,
            blue: Double(hex & 0xFF) / 255,
            opacity: 1
        )
    }

    static let appGreen = Color(hex: 0x99CC72)
    static let appPink = Color(hex: 0xDD88C1)
    static let appYellow = Color(hex: 0xFFF183)
    static let appBlue = Color(hex: 0x407ADD)

    /// Not in the main palette: used for the dark confetti pieces and as a text color.
    static let appInk = Color(hex: 0x1C1C1E)
    /// Light tint of the blue, used as the empty avatar background.
    static let appSky = Color(hex: 0xE8EFFB)
}
