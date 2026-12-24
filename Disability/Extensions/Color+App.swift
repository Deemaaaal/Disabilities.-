import SwiftUI

// MARK: - App colors
extension Color {
    static let appGreen  = Color(hex: 0x99CC72)
    static let appYellow = Color(hex: 0xFFF183)
    static let appPink   = Color(hex: 0xDD88C1)
    static let appBlue   = Color(hex: 0x407ADD)
    static let appGray   = Color(hex: 0xE9EBF2)
    static let appInk    = Color(hex: 0x1C1C1E)
    static let appSub    = Color(hex: 0x6B6F7B)
    static let appRed    = Color(hex: 0xE5484D)

    init(hex: UInt32) {
        self.init(
            red:   Double((hex >> 16) & 0xFF) / 255,
            green: Double((hex >> 8) & 0xFF) / 255,
            blue:  Double(hex & 0xFF) / 255
        )
    }
}
