import SwiftUI

/// Team design system colors, from the Sketch file.
enum AppColor {
    static let green = Color(hex: 0x99CC72)
    static let pink = Color(hex: 0xDD88C1)
    static let yellow = Color(hex: 0xFFF183)
    static let blue = Color(hex: 0x407ADD)
    static let cream = Color(hex: 0xFFFCE9)
    static let navy = Color(hex: 0x1C2233)
    static let field = Color(hex: 0xE9EBF2)
    static let secondaryText = Color(hex: 0x5E6577)
    static let gridLine = Color(hex: 0xE6E77A)
}

extension Color {
    init(hex: UInt32) {
        self.init(
            red: Double((hex >> 16) & 0xFF) / 255,
            green: Double((hex >> 8) & 0xFF) / 255,
            blue: Double(hex & 0xFF) / 255
        )
    }
}

/// SF Pro at the team sizes: 28 / 17 / 12.
enum AppFont {
    static let title = Font.system(size: 28, weight: .bold)
    static let body = Font.system(size: 17, weight: .semibold)
    static let caption = Font.system(size: 12, weight: .regular)
}

/// Full-width green button used on every screen.
struct PrimaryButtonStyle: ButtonStyle {
    var fill: Color = AppColor.green

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(size: 22, weight: .bold))
            .foregroundStyle(AppColor.navy)
            .frame(maxWidth: .infinity, minHeight: 64)
            .background(fill, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
            .opacity(configuration.isPressed ? 0.8 : 1)
            .scaleEffect(configuration.isPressed ? 0.98 : 1)
            .animation(.easeOut(duration: 0.15), value: configuration.isPressed)
    }
}
