import SwiftUI

extension Color {
    static let leaf = Color(hex: 0x99CC72), rose = Color(hex: 0xDD88C1), sun = Color(hex: 0xFFF183)
    static let sky = Color(hex: 0x407ADD), navy = Color(hex: 0x1C2233), field = Color(hex: 0xE9EBF2)
    static let muted = Color(hex: 0x5E6577), gridLine = Color(hex: 0xE6E77A), alert = Color(hex: 0xB3261E)
}

extension Font {
    static let heading = Font.system(size: 17, weight: .semibold)
    static let hint = Font.system(size: 12)
    static let choice = Font.system(size: 26, weight: .bold)
    static let segment = Font.system(size: 20, weight: .semibold)
    static let itemName = Font.system(size: 15, weight: .semibold)
    static let pageTitle = Font.system(size: 28, weight: .bold)
    static let icon = Font.system(size: 22, weight: .semibold)
    static let bigNumber = Font.system(size: 56, weight: .bold, design: .rounded)
}

extension View {
    /// Light grey rounded fill used behind fields, panels and the count bar.
    func panel(_ radius: CGFloat = 18) -> some View { background(Color.field, in: .rect(cornerRadius: radius)) }

    /// Keeps `size` equal to the whole screen (the keyboard doesn't change it), so pages can fit every iPad.
    func readScreen(_ size: Binding<CGSize>) -> some View {
        background(Color.clear.ignoresSafeArea().onGeometryChange(for: CGSize.self) { $0.size } action: { size.wrappedValue = $0 })
    }
}

struct PrimaryButton: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(size: 22, weight: .bold)).foregroundStyle(Color.navy)
            .frame(maxWidth: .infinity, minHeight: 64)
            .background(Color.leaf, in: .rect(cornerRadius: 18))
            .opacity(configuration.isPressed ? 0.8 : 1)
    }
}

/// Selectable tile: green when on, used for gender, level, place, count and items.
struct Tile<Label: View>: View {
    var on: Bool
    var off = Color.field
    let action: () -> Void
    @ViewBuilder var label: Label

    var body: some View {
        Button(action: action) {
            label.foregroundStyle(Color.navy).frame(maxWidth: .infinity)
                .background(on ? Color.leaf : off, in: .rect(cornerRadius: 18))
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(on ? .isSelected : [])
    }
}

/// One option in the 5 / 10 / رقم آخر bar.
struct Segment: View {
    let title: String
    var on: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title).font(.segment).foregroundStyle(Color.navy)
                .frame(maxWidth: .infinity, minHeight: 52).background(on ? Color.leaf : .clear, in: .rect(cornerRadius: 14))
        }
        .buttonStyle(.plain).accessibilityAddTraits(on ? .isSelected : [])
    }
}

/// Green grid header with the Sketch doodles.
struct PatternHeader<Center: View>: View {
    @ViewBuilder var center: Center

    var body: some View {
        ZStack {
            Color.leaf
            Canvas { ctx, s in
                let (w, h) = (s.width, s.height)
                var grid = Path()
                for i in 1..<10 { grid.addLines([.init(x: w * CGFloat(i) / 10, y: 0), .init(x: w * CGFloat(i) / 10, y: h)]) }
                grid.addLines([.init(x: 0, y: h / 2), .init(x: w, y: h / 2)])
                ctx.stroke(grid, with: .color(.gridLine), lineWidth: 4)

                var star = Path()
                for i in 0..<6 {
                    let a = Double(i) * .pi / 6, d = CGPoint(x: cos(a) * 28, y: sin(a) * 28)
                    star.addLines([.init(x: w * 0.14 - d.x, y: h * 0.3 - d.y), .init(x: w * 0.14 + d.x, y: h * 0.3 + d.y)])
                }
                ctx.stroke(star, with: .color(.sky), style: .init(lineWidth: 8, lineCap: .round))

                let loop: [CGFloat] = [0, 6, 37, 6, 63, 36, 45, 50, 30, 66, 15, 48, 33, 36, 60, 18, 97, 60, 82, 86, 67, 102, 57, 84, 75, 72, 97, 60, 120, 114, 150, 114]
                let wave: [CGFloat] = [0, 0, 24, 0, 50, 20, 50, 60, 50, 102, 90, 71, 110, 94, 130, 119, 140, 178, 200, 162]
                ctx.stroke(curve(loop, x: w * 0.06 - 75, y: h * 0.82 - 60), with: .color(.rose), style: .init(lineWidth: 8, lineCap: .round))
                ctx.stroke(curve(wave, x: w * 0.92 - 100, y: h * 0.32 - 85), with: .color(.sun), style: .init(lineWidth: 14, lineCap: .round))

                var bow = Path()
                for r in [45.0, 30, 15] { bow.addArc(center: .init(x: w * 0.79, y: h * 0.86 + 24), radius: r, startAngle: .degrees(180), endAngle: .zero, clockwise: false) }
                ctx.stroke(bow, with: .color(.rose), style: .init(lineWidth: 7, lineCap: .round))
            }
            .accessibilityHidden(true)
            center
        }
        .frame(height: 230).clipped()
    }

    /// Cubic curves from a flat list: start point, then (control1, control2, end) triples.
    private func curve(_ p: [CGFloat], x: CGFloat, y: CGFloat) -> Path {
        var path = Path()
        path.move(to: .init(x: p[0], y: p[1]))
        for i in stride(from: 2, to: p.count, by: 6) {
            path.addCurve(to: .init(x: p[i + 4], y: p[i + 5]), control1: .init(x: p[i], y: p[i + 1]), control2: .init(x: p[i + 2], y: p[i + 3]))
        }
        return path.applying(.init(translationX: x, y: y))
    }
}

struct PhotoRing: View {
    var photo: UIImage?

    var body: some View {
        Circle().fill(.white)
            .overlay {
                if let photo { Image(uiImage: photo).resizable().scaledToFill().clipShape(.circle).padding(12) }
                else { Image(systemName: "camera").font(.system(size: 40)).foregroundStyle(Color.sun) }
            }
            .overlay(Circle().strokeBorder(Color.sun, lineWidth: 12))
            .frame(width: 170, height: 170)
    }
}

/// Flat drawings in the app's style, drawn on a 100×100 grid and scaled.
struct ItemArt: View {
    let item: HomeItem
    var size: CGFloat = 80

    var body: some View {
        ZStack {
            switch item {
            case .toothbrush:
                ZStack {
                    box(.sky, 70, 11, 5, x: -12)
                    box(.white, 26, 14, 5, x: 30)
                    HStack(spacing: 2) { ForEach(0..<3, id: \.self) { _ in box(.leaf, 6, 13, 2) } }.offset(x: 30, y: -13)
                }
                .rotationEffect(.degrees(-38))
            case .soap:
                box(.rose, 74, 38, 16, y: 14)
                Capsule().fill(.white).frame(width: 30, height: 4).offset(x: -10, y: 8)
                box(.white, 10, 10, 5, x: 4, y: -18)
                box(.white, 15, 15, 7.5, x: 16, y: -20)
                box(.white, 9, 9, 4.5, x: 28, y: -32)
            case .toothpaste:
                let tube = Path { $0.addLines([.init(x: 16, y: 33), .init(x: 80, y: 40), .init(x: 80, y: 60), .init(x: 16, y: 67)]); $0.closeSubpath() }
                ZStack {
                    box(Color(hex: 0xB9BFCE), 7, 34, 2, x: -37)
                    tube.fill(.white)
                    Rectangle().fill(Color.sky).frame(width: 20, height: 25).offset(x: -8)
                    tube.stroke(Color.navy, lineWidth: 2.5)
                    box(.rose, 13, 18, 3, x: 37)
                }
                .rotationEffect(.degrees(-10))
            }
        }
        .frame(width: 100, height: 100)
        .scaleEffect(size / 100)
        .frame(width: size, height: size)
        .environment(\.layoutDirection, .leftToRight)
        .accessibilityHidden(true)
    }

    private func box(_ fill: Color, _ w: CGFloat, _ h: CGFloat, _ r: CGFloat, x: CGFloat = 0, y: CGFloat = 0) -> some View {
        RoundedRectangle(cornerRadius: r).fill(fill)
            .overlay(RoundedRectangle(cornerRadius: r).stroke(Color.navy, lineWidth: 2.5))
            .frame(width: w, height: h).offset(x: x, y: y)
    }
}
