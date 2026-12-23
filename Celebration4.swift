import SwiftUI

private let c4Green = Color(red: 0x99 / 255, green: 0xCC / 255, blue: 0x72 / 255)
private let c4Line = Color(red: 0xDC / 255, green: 0xE2 / 255, blue: 0x7A / 255)
private let c4Yellow = Color(red: 0xFF / 255, green: 0xF0 / 255, blue: 0x85 / 255)
private let c4Pink = Color(red: 0xDD / 255, green: 0x88 / 255, blue: 0xC1 / 255)
private let c4Blue = Color(red: 0x42 / 255, green: 0x7A / 255, blue: 0xDB / 255)
private let c4Dark = Color(red: 0x1D / 255, green: 0x20 / 255, blue: 0x33 / 255)
private let c4Empty = Color(red: 0xDA / 255, green: 0xE6 / 255, blue: 0xF8 / 255)

private struct HeartItem: Identifiable {
    let id: Int
    let x: CGFloat
    let startY: CGFloat
    let size: CGFloat
    let speed: CGFloat
    let color: Color
}

struct Celebration4: View {
    var childImage: String = ""

    @State private var start = Date()

    private let hearts = [
        HeartItem(id: 0, x: 88, startY: 88, size: 96, speed: 70, color: c4Pink),
        HeartItem(id: 1, x: 244, startY: 216, size: 68, speed: 55, color: .white),
        HeartItem(id: 2, x: 96, startY: 364, size: 76, speed: 85, color: c4Yellow),
        HeartItem(id: 3, x: 360, startY: 68, size: 60, speed: 60, color: c4Yellow),
        HeartItem(id: 4, x: 592, startY: 92, size: 120, speed: 50, color: c4Pink),
        HeartItem(id: 5, x: 820, startY: 68, size: 60, speed: 65, color: .white),
        HeartItem(id: 6, x: 936, startY: 216, size: 68, speed: 80, color: c4Pink),
        HeartItem(id: 7, x: 1092, startY: 88, size: 96, speed: 60, color: c4Yellow),
        HeartItem(id: 8, x: 1084, startY: 364, size: 76, speed: 75, color: .white),
        HeartItem(id: 9, x: 436, startY: 748, size: 68, speed: 65, color: .white),
        HeartItem(id: 10, x: 592, startY: 756, size: 80, speed: 55, color: c4Yellow),
        HeartItem(id: 11, x: 744, startY: 748, size: 68, speed: 70, color: c4Pink)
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
        .background(c4Green)
        .ignoresSafeArea()
        .onAppear { start = Date() }
    }

    private func board(time: TimeInterval) -> some View {
        let cycle = time.truncatingRemainder(dividingBy: 4)
        let draw = CGFloat(min(cycle / 2.5, 1))
        let float = CGFloat(sin(time * 1.5)) * 8

        return ZStack {
            GridLines()
                .stroke(c4Line, lineWidth: 4)

            ForEach(hearts) { heart in
                let travelled = 900 - heart.startY + CGFloat(time) * heart.speed
                let y = 900 - travelled.truncatingRemainder(dividingBy: 980)

                HeartShape()
                    .fill(heart.color)
                    .overlay(HeartShape().stroke(c4Dark, style: StrokeStyle(lineWidth: 4, lineJoin: .round)))
                    .frame(width: heart.size, height: heart.size * 0.8)
                    .position(x: heart.x, y: y)
            }

            band(radius: 432, color: c4Pink, progress: draw)
            band(radius: 376, color: c4Yellow, progress: draw)
            band(radius: 320, color: c4Blue, progress: draw)

            cloud.position(x: 216, y: 648 + float)
            cloud.position(x: 964, y: 648 - float)

            childFrame
                .scaleEffect(pop(time: time, delay: 2.5))
                .position(x: 590, y: 552)
        }
    }

    private func band(radius: CGFloat, color: Color, progress: CGFloat) -> some View {
        ZStack {
            Arch(radius: radius)
                .trim(from: 0, to: progress)
                .stroke(c4Dark, lineWidth: 64)
            Arch(radius: radius)
                .trim(from: 0, to: progress)
                .stroke(color, lineWidth: 56)
        }
    }

    private var cloud: some View {
        ZStack {
            cloudCircles(extra: 4, color: c4Dark)
            cloudCircles(extra: 0, color: .white)
        }
        .frame(width: 288, height: 200)
    }

    private func cloudCircles(extra: CGFloat, color: Color) -> some View {
        ZStack {
            Circle().fill(color).frame(width: 112 + extra * 2, height: 112 + extra * 2).offset(x: -80, y: 16)
            Circle().fill(color).frame(width: 152 + extra * 2, height: 152 + extra * 2).offset(x: 0, y: -24)
            Circle().fill(color).frame(width: 120 + extra * 2, height: 120 + extra * 2).offset(x: 84, y: 12)
            Circle().fill(color).frame(width: 128 + extra * 2, height: 128 + extra * 2).offset(x: 4, y: 32)
        }
    }

    private var childFrame: some View {
        ZStack {
            Circle().fill(c4Yellow).frame(width: 296, height: 296)
            Circle().fill(Color.white).frame(width: 264, height: 264)
            Circle().fill(c4Empty).frame(width: 248, height: 248)

            if !childImage.isEmpty {
                Image(childImage)
                    .resizable()
                    .scaledToFill()
                    .frame(width: 248, height: 248)
                    .clipShape(Circle())
            }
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

private struct Arch: Shape {
    let radius: CGFloat

    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.addArc(center: CGPoint(x: 590, y: 640), radius: radius,
                    startAngle: .degrees(180), endAngle: .degrees(360), clockwise: false)
        return path
    }
}

private struct HeartShape: Shape {
    func path(in rect: CGRect) -> Path {
        let w = rect.width
        let h = rect.height
        var path = Path()
        path.move(to: CGPoint(x: w * 0.5, y: h))
        path.addCurve(to: CGPoint(x: w * 0.28, y: 0),
                      control1: CGPoint(x: -w * 0.12, y: h * 0.55),
                      control2: CGPoint(x: 0, y: -h * 0.08))
        path.addCurve(to: CGPoint(x: w * 0.5, y: h * 0.28),
                      control1: CGPoint(x: w * 0.4, y: h * 0.02),
                      control2: CGPoint(x: w * 0.5, y: h * 0.16))
        path.addCurve(to: CGPoint(x: w * 0.72, y: 0),
                      control1: CGPoint(x: w * 0.5, y: h * 0.16),
                      control2: CGPoint(x: w * 0.6, y: h * 0.02))
        path.addCurve(to: CGPoint(x: w * 0.5, y: h),
                      control1: CGPoint(x: w, y: -h * 0.08),
                      control2: CGPoint(x: w * 1.12, y: h * 0.55))
        path.closeSubpath()
        return path
    }
}

#Preview(traits: .landscapeLeft) {
    Celebration4()
}
