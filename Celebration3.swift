import SwiftUI

private let c3Green = Color(red: 0x99 / 255, green: 0xCC / 255, blue: 0x72 / 255)
private let c3Line = Color(red: 0xDC / 255, green: 0xE2 / 255, blue: 0x7A / 255)
private let c3Yellow = Color(red: 0xFF / 255, green: 0xF0 / 255, blue: 0x85 / 255)
private let c3Pink = Color(red: 0xDD / 255, green: 0x88 / 255, blue: 0xC1 / 255)
private let c3Blue = Color(red: 0x42 / 255, green: 0x7A / 255, blue: 0xDB / 255)
private let c3Dark = Color(red: 0x1D / 255, green: 0x20 / 255, blue: 0x33 / 255)
private let c3Empty = Color(red: 0xDA / 255, green: 0xE6 / 255, blue: 0xF8 / 255)

private struct BalloonItem: Identifiable {
    let id: Int
    let x: CGFloat
    let startY: CGFloat
    let speed: CGFloat
    let color: Color
}

private struct StarItem: Identifiable {
    let id: Int
    let x: CGFloat
    let y: CGFloat
    let size: CGFloat
    let color: Color
}

struct Celebration3: View {
    var childImage: String = ""

    @State private var start = Date()

    private let balloons = [
        BalloonItem(id: 0, x: 148, startY: 204, speed: 90, color: c3Pink),
        BalloonItem(id: 1, x: 276, startY: 452, speed: 70, color: c3Blue),
        BalloonItem(id: 2, x: 108, startY: 556, speed: 110, color: c3Yellow),
        BalloonItem(id: 3, x: 1032, startY: 204, speed: 80, color: c3Blue),
        BalloonItem(id: 4, x: 904, startY: 452, speed: 100, color: c3Yellow),
        BalloonItem(id: 5, x: 1072, startY: 556, speed: 75, color: c3Pink)
    ]

    private let bigStars = [
        StarItem(id: 0, x: 428, y: 196, size: 112, color: c3Yellow),
        StarItem(id: 1, x: 592, y: 132, size: 152, color: c3Yellow),
        StarItem(id: 2, x: 752, y: 196, size: 112, color: c3Yellow)
    ]

    private let smallStars = [
        StarItem(id: 0, x: 360, y: 88, size: 36, color: .white),
        StarItem(id: 1, x: 820, y: 88, size: 36, color: c3Pink),
        StarItem(id: 2, x: 300, y: 268, size: 28, color: c3Yellow),
        StarItem(id: 3, x: 880, y: 268, size: 28, color: .white),
        StarItem(id: 4, x: 392, y: 696, size: 44, color: c3Pink),
        StarItem(id: 5, x: 788, y: 696, size: 44, color: .white),
        StarItem(id: 6, x: 592, y: 736, size: 32, color: c3Yellow)
    ]

    var body: some View {
        GeometryReader { geo in
            let scale = min(geo.size.width / 1180, geo.size.height / 820)

            TimelineView(.animation) { context in
                board(time: context.date.timeIntervalSince(start))
            }
            .frame(width: 1180, height: 820)
            .clipped()
            .environment(\.layoutDirection, .leftToRight)
            .scaleEffect(scale)
            .frame(width: geo.size.width, height: geo.size.height)
        }
        .background(c3Green)
        .ignoresSafeArea()
        .onAppear { start = Date() }
    }

    private func board(time: TimeInterval) -> some View {
        ZStack {
            GridLines()
                .stroke(c3Line, lineWidth: 4)

            Rays()
                .fill(c3Yellow.opacity(0.65))
                .frame(width: 528, height: 528)
                .rotationEffect(.degrees(time * 8))
                .position(x: 590, y: 432)

            ForEach(smallStars) { star in
                starView(star)
                    .opacity(0.75 + 0.25 * sin(time * 2 + Double(star.id)))
                    .position(x: star.x, y: star.y)
            }

            ForEach(balloons) { balloon in
                let travelled = 920 - balloon.startY + CGFloat(time) * balloon.speed
                let y = 920 - travelled.truncatingRemainder(dividingBy: 1100)

                balloonView(color: balloon.color)
                    .position(x: balloon.x, y: y + 48)
            }

            ForEach(bigStars) { star in
                starView(star)
                    .scaleEffect(pop(time: time, delay: Double(star.id) * 0.3))
                    .position(x: star.x, y: star.y)
            }

            childFrame
                .position(x: 590, y: 432)
        }
    }

    private var childFrame: some View {
        ZStack {
            Circle().fill(c3Yellow).frame(width: 296, height: 296)
            Circle().fill(Color.white).frame(width: 264, height: 264)
            Circle().fill(c3Empty).frame(width: 248, height: 248)

            if !childImage.isEmpty {
                Image(childImage)
                    .resizable()
                    .scaledToFill()
                    .frame(width: 248, height: 248)
                    .clipShape(Circle())
            }
        }
    }

    private func starView(_ star: StarItem) -> some View {
        StarShape()
            .fill(star.color)
            .overlay(StarShape().stroke(c3Dark, style: StrokeStyle(lineWidth: 4, lineJoin: .round)))
            .frame(width: star.size, height: star.size)
    }

    private func balloonView(color: Color) -> some View {
        VStack(spacing: 0) {
            Ellipse()
                .fill(color)
                .overlay(Ellipse().stroke(c3Dark, lineWidth: 4))
                .frame(width: 112, height: 144)

            Knot()
                .fill(color)
                .overlay(Knot().stroke(c3Dark, style: StrokeStyle(lineWidth: 4, lineJoin: .round)))
                .frame(width: 24, height: 16)

            BalloonString()
                .stroke(c3Dark, style: StrokeStyle(lineWidth: 3, lineCap: .round))
                .frame(width: 32, height: 80)
        }
    }

    private func pop(time: TimeInterval, delay: Double) -> CGFloat {
        let progress = min(max((time - delay) / 0.6, 0), 1)
        return CGFloat(progress + 0.25 * sin(progress * .pi))
    }
}

private struct GridLines: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        for x in stride(from: CGFloat(124), to: rect.width, by: 118) {
            path.move(to: CGPoint(x: x, y: 0))
            path.addLine(to: CGPoint(x: x, y: rect.height))
        }
        for y in [CGFloat(132), 404, 676] {
            path.move(to: CGPoint(x: 0, y: y))
            path.addLine(to: CGPoint(x: rect.width, y: y))
        }
        return path
    }
}

private struct Rays: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        func point(_ radius: CGFloat, _ angle: CGFloat) -> CGPoint {
            CGPoint(x: rect.midX + radius * cos(angle), y: rect.midY + radius * sin(angle))
        }
        for i in 0..<16 {
            let angle = CGFloat(i) * .pi / 8
            path.move(to: point(160, angle - 0.035))
            path.addLine(to: point(264, angle - 0.075))
            path.addLine(to: point(264, angle + 0.075))
            path.addLine(to: point(160, angle + 0.035))
            path.closeSubpath()
        }
        return path
    }
}

private struct StarShape: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        let outer = rect.width / 2
        for i in 0..<10 {
            let radius = i % 2 == 0 ? outer : outer * 0.5
            let angle = -CGFloat.pi / 2 + CGFloat(i) * .pi / 5
            let point = CGPoint(x: rect.midX + radius * cos(angle), y: rect.midY + radius * sin(angle))
            if i == 0 {
                path.move(to: point)
            } else {
                path.addLine(to: point)
            }
        }
        path.closeSubpath()
        return path
    }
}

private struct Knot: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.midX, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY))
        path.addLine(to: CGPoint(x: rect.minX, y: rect.maxY))
        path.closeSubpath()
        return path
    }
}

private struct BalloonString: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.midX, y: 0))
        path.addQuadCurve(to: CGPoint(x: rect.midX, y: rect.midY),
                          control: CGPoint(x: rect.minX, y: rect.height * 0.25))
        path.addQuadCurve(to: CGPoint(x: rect.midX, y: rect.maxY),
                          control: CGPoint(x: rect.maxX, y: rect.height * 0.75))
        return path
    }
}

#Preview(traits: .landscapeLeft) {
    Celebration3()
}
