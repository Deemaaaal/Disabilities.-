import SwiftUI

// MARK: - Header decorations (grid, asterisk, squiggles, rainbow)
struct HeaderDecorations: View {
    var body: some View {
        GeometryReader { geo in
            let w = geo.size.width
            let h = geo.size.height
            let s = w / 1194   // scale from the 1194 design width

            ZStack(alignment: .topLeading) {
                // Light yellow grid
                Path { p in
                    var x: CGFloat = 125 * s
                    while x < w {
                        p.move(to: CGPoint(x: x, y: 0))
                        p.addLine(to: CGPoint(x: x, y: h))
                        x += 98 * s
                    }
                    p.move(to: CGPoint(x: 0, y: 133))
                    p.addLine(to: CGPoint(x: w, y: 133))
                }
                .stroke(Color.appYellow.opacity(0.7), lineWidth: 4)

                // Blue asterisk (top left)
                Image(systemName: "asterisk")
                    .font(.system(size: 64, weight: .black))
                    .foregroundStyle(Color.appBlue)
                    .position(x: 177 * s, y: 81)

                // Pink curly line (left)
                Path { p in
                    p.move(to: CGPoint(x: 0, y: 145))
                    p.addCurve(to: CGPoint(x: 55, y: 125),
                               control1: CGPoint(x: 40, y: 165), control2: CGPoint(x: 72, y: 140))
                    p.addCurve(to: CGPoint(x: 45, y: 168),
                               control1: CGPoint(x: 38, y: 108), control2: CGPoint(x: 18, y: 140))
                    p.addCurve(to: CGPoint(x: 108, y: 180),
                               control1: CGPoint(x: 70, y: 198), control2: CGPoint(x: 110, y: 202))
                    p.addCurve(to: CGPoint(x: 86, y: 190),
                               control1: CGPoint(x: 106, y: 160), control2: CGPoint(x: 80, y: 168))
                    p.addCurve(to: CGPoint(x: 158, y: 258),
                               control1: CGPoint(x: 94, y: 222), control2: CGPoint(x: 135, y: 262))
                }
                .applying(CGAffineTransform(scaleX: s, y: 1))
                .stroke(Color.appPink, style: StrokeStyle(lineWidth: 10, lineCap: .round, lineJoin: .round))

                // Yellow wave (top right)
                Path { p in
                    p.move(to: CGPoint(x: 985, y: -5))
                    p.addCurve(to: CGPoint(x: 1050, y: 75),
                               control1: CGPoint(x: 1000, y: 40), control2: CGPoint(x: 1062, y: 42))
                    p.addCurve(to: CGPoint(x: 1112, y: 102),
                               control1: CGPoint(x: 1040, y: 105), control2: CGPoint(x: 1090, y: 120))
                    p.addCurve(to: CGPoint(x: 1150, y: 142),
                               control1: CGPoint(x: 1135, y: 85), control2: CGPoint(x: 1160, y: 110))
                    p.addCurve(to: CGPoint(x: 1200, y: 152),
                               control1: CGPoint(x: 1142, y: 170), control2: CGPoint(x: 1180, y: 178))
                }
                .applying(CGAffineTransform(scaleX: s, y: 1))
                .stroke(Color.appYellow, style: StrokeStyle(lineWidth: 14, lineCap: .round, lineJoin: .round))

                // Pink rainbow (bottom right)
                ForEach([48.0, 32.0, 16.0], id: \.self) { r in
                    Path { p in
                        p.addArc(center: CGPoint(x: 938 * s, y: 258),
                                 radius: r, startAngle: .degrees(200), endAngle: .degrees(340),
                                 clockwise: false)
                    }
                    .stroke(Color.appPink, style: StrokeStyle(lineWidth: 8, lineCap: .round))
                }
            }
        }
        .environment(\.layoutDirection, .leftToRight)
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }
}
