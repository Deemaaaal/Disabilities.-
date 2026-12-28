import SwiftUI

// The only place for colors, fonts and shared styles.

extension Color {
    init(hex: UInt32) {
        self.init(.sRGB,
                  red: Double((hex >> 16) & 0xFF) / 255,
                  green: Double((hex >> 8) & 0xFF) / 255,
                  blue: Double(hex & 0xFF) / 255,
                  opacity: 1)
    }

    // for colors written in the JSON, such as "#DD88C1"
    init(hex: String) {
        self.init(hex: UInt32(hex.replacingOccurrences(of: "#", with: ""), radix: 16) ?? 0)
    }

    static let appGreen = Color(hex: 0x99CC72)
    static let appPink = Color(hex: 0xDD88C1)
    static let appYellow = Color(hex: 0xFFF183)
    static let appBlue = Color(hex: 0x407ADD)
    static let appInk = Color(hex: 0x1C1C1E)
    static let appSky = Color(hex: 0xE8EFFB)
    static let appGray = Color(hex: 0xE9EBF2)
    static let appSub = Color(hex: 0x5E6577)
    static let appRed = Color(hex: 0xB3261E)
    static let gridLine = Color(hex: 0xE6E77A)
}

// Built on text styles, so they follow Dynamic Type.
extension Font {
    static let pageTitle = Font.title.bold()
    static let choice = Font.title.bold()
    static let icon = Font.title2.weight(.semibold)
    static let segment = Font.title3.weight(.semibold)
    static let heading = Font.headline
    static let itemName = Font.subheadline.weight(.semibold)
    static let hint = Font.caption
    static let bigNumber = Font.system(.largeTitle, design: .rounded, weight: .bold)
}

extension View {
    /// Light grey rounded fill behind fields and panels.
    func panel(_ radius: CGFloat = 18) -> some View {
        background(Color.appGray, in: .rect(cornerRadius: radius))
    }

    /// Small instruction in the bottom corner. `ownStrip` gives it its own space, so it never covers the lesson.
    @ViewBuilder func cornerHint(_ text: String, ownStrip: Bool) -> some View {
        let hint = Label(text, systemImage: "info.circle")
            .font(.itemName).foregroundStyle(Color.appInk)
            .padding(.horizontal, 14).padding(.vertical, 8)
            .background(.white.opacity(0.9), in: .rect(cornerRadius: 16))
            .allowsHitTesting(false)
        if ownStrip {
            safeAreaInset(edge: .bottom, alignment: .leading, spacing: 0) { hint.padding(.horizontal, 16) }
        } else {
            overlay(alignment: .bottomLeading) { hint.frame(maxWidth: 180, alignment: .leading).padding(8) }
        }
    }

    /// Keeps `size` equal to the whole screen (the keyboard doesn't change it), so pages can fit every iPad.
    func readScreen(_ size: Binding<CGSize>) -> some View {
        background(Color.clear.ignoresSafeArea().onGeometryChange(for: CGSize.self) { $0.size } action: { size.wrappedValue = $0 })
    }
}

struct PrimaryButton: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.title2.bold())
            .foregroundStyle(Color.appInk)
            .frame(maxWidth: .infinity, minHeight: 64)
            .background(Color.appGreen, in: .rect(cornerRadius: 18))
            .opacity(configuration.isPressed ? 0.8 : 1)
    }
}
