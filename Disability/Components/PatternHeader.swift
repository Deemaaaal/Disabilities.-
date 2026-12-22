import SwiftUI

/// The green grid header with doodles, shared by the registration and goal screens.
struct PatternHeader<Center: View>: View {
    var height: CGFloat = 230
    @ViewBuilder var center: Center

    var body: some View {
        ZStack {
            AppColor.green
            GridLines()
            Doodles()
                // Decoration keeps the Sketch layout in both reading directions.
                .environment(\.layoutDirection, .leftToRight)
            center
        }
        .frame(height: height)
        .frame(maxWidth: .infinity)
        .clipped()
        .accessibilityElement(children: .contain)
    }
}

private struct GridLines: View {
    var body: some View {
        Canvas { context, size in
            var path = Path()
            let column = size.width / 10
            var x = column
            while x < size.width {
                path.move(to: CGPoint(x: x, y: 0))
                path.addLine(to: CGPoint(x: x, y: size.height))
                x += column
            }
            let midY = size.height * 0.5
            path.move(to: CGPoint(x: 0, y: midY))
            path.addLine(to: CGPoint(x: size.width, y: midY))
            context.stroke(path, with: .color(AppColor.gridLine), lineWidth: 4)
        }
        .accessibilityHidden(true)
    }
}

private struct Doodles: View {
    var body: some View {
        GeometryReader { proxy in
            let w = proxy.size.width
            let h = proxy.size.height
            ZStack {
                Asterisk()
                    .stroke(AppColor.blue, style: StrokeStyle(lineWidth: 8, lineCap: .round))
                    .frame(width: 56, height: 56)
                    .position(x: w * 0.14, y: h * 0.3)

                PinkLoop()
                    .stroke(AppColor.pink, style: StrokeStyle(lineWidth: 8, lineCap: .round, lineJoin: .round))
                    .frame(width: 150, height: 120)
                    .position(x: w * 0.06, y: h * 0.82)

                YellowWave()
                    .stroke(AppColor.yellow, style: StrokeStyle(lineWidth: 14, lineCap: .round, lineJoin: .round))
                    .frame(width: 200, height: 170)
                    .position(x: w * 0.92, y: h * 0.32)

                Rainbow()
                    .stroke(AppColor.pink, style: StrokeStyle(lineWidth: 7, lineCap: .round))
                    .frame(width: 90, height: 48)
                    .position(x: w * 0.79, y: h * 0.86)
            }
        }
        .accessibilityHidden(true)
    }
}

private struct Asterisk: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        let c = CGPoint(x: rect.midX, y: rect.midY)
        let r = min(rect.width, rect.height) / 2
        for i in 0..<6 {
            let angle = Double(i) * .pi / 6
            let dx = CGFloat(cos(angle)) * r
            let dy = CGFloat(sin(angle)) * r
            path.move(to: CGPoint(x: c.x - dx, y: c.y - dy))
            path.addLine(to: CGPoint(x: c.x + dx, y: c.y + dy))
        }
        return path
    }
}

private struct PinkLoop: Shape {
    func path(in rect: CGRect) -> Path {
        let w = rect.width, h = rect.height
        var path = Path()
        path.move(to: CGPoint(x: 0, y: h * 0.05))
        path.addCurve(to: CGPoint(x: w * 0.3, y: h * 0.42),
                      control1: CGPoint(x: w * 0.25, y: h * 0.05),
                      control2: CGPoint(x: w * 0.42, y: h * 0.3))
        path.addCurve(to: CGPoint(x: w * 0.22, y: h * 0.3),
                      control1: CGPoint(x: w * 0.2, y: h * 0.55),
                      control2: CGPoint(x: w * 0.1, y: h * 0.4))
        path.addCurve(to: CGPoint(x: w * 0.55, y: h * 0.72),
                      control1: CGPoint(x: w * 0.4, y: h * 0.15),
                      control2: CGPoint(x: w * 0.65, y: h * 0.5))
        path.addCurve(to: CGPoint(x: w * 0.5, y: h * 0.6),
                      control1: CGPoint(x: w * 0.45, y: h * 0.85),
                      control2: CGPoint(x: w * 0.38, y: h * 0.7))
        path.addCurve(to: CGPoint(x: w, y: h * 0.95),
                      control1: CGPoint(x: w * 0.65, y: h * 0.5),
                      control2: CGPoint(x: w * 0.8, y: h * 0.95))
        return path
    }
}

private struct YellowWave: Shape {
    func path(in rect: CGRect) -> Path {
        let w = rect.width, h = rect.height
        var path = Path()
        path.move(to: CGPoint(x: 0, y: 0))
        path.addCurve(to: CGPoint(x: w * 0.25, y: h * 0.35),
                      control1: CGPoint(x: w * 0.12, y: 0),
                      control2: CGPoint(x: w * 0.25, y: h * 0.12))
        path.addCurve(to: CGPoint(x: w * 0.55, y: h * 0.55),
                      control1: CGPoint(x: w * 0.25, y: h * 0.6),
                      control2: CGPoint(x: w * 0.45, y: h * 0.42))
        path.addCurve(to: CGPoint(x: w, y: h * 0.95),
                      control1: CGPoint(x: w * 0.65, y: h * 0.7),
                      control2: CGPoint(x: w * 0.7, y: h * 1.05))
        return path
    }
}

private struct Rainbow: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        let c = CGPoint(x: rect.midX, y: rect.maxY)
        for radius in [rect.width / 2, rect.width / 3, rect.width / 6] {
            path.addArc(center: c, radius: radius, startAngle: .degrees(180), endAngle: .degrees(0), clockwise: false)
        }
        return path
    }
}

/// White circle with a yellow ring, showing the child's photo or a camera icon.
struct PhotoRing: View {
    var image: Image?
    var size: CGFloat = 170

    var body: some View {
        ZStack {
            Circle().fill(.white)
            if let image {
                image
                    .resizable()
                    .scaledToFill()
                    .frame(width: size - 24, height: size - 24)
                    .clipShape(Circle())
            } else {
                Image(systemName: "camera")
                    .font(.system(size: size * 0.24, weight: .medium))
                    .foregroundStyle(AppColor.yellow)
            }
        }
        .frame(width: size, height: size)
        .overlay(Circle().strokeBorder(AppColor.yellow, lineWidth: 12))
    }
}

#Preview {
    PatternHeader { PhotoRing() }
}
