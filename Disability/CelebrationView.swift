import SwiftUI

/// Encouragement screen shown after a good answer:
/// green background, yellow grid, a light falling confetti and a party hat.
/// The middle is a slot for the child's photo; the hat sits on top of it.
///
/// Usage:
///     CelebrationView()                         // no photo yet (hat only)
///
///     // later, with the child's photo (it is sized automatically):
///     CelebrationView {
///         ChildAvatarView(image: childImage, showsRing: false)
///     }
struct CelebrationView<Content: View>: View {

    private let hatImageName: String
    private let showsGrid: Bool
    private let content: Content

    init(
        hatImageName: String = "party_hat",
        showsGrid: Bool = true,
        @ViewBuilder content: () -> Content
    ) {
        self.hatImageName = hatImageName
        self.showsGrid = showsGrid
        self.content = content()
    }

    var body: some View {
        GeometryReader { proxy in
            let side = min(proxy.size.width, proxy.size.height) * CelebrationLayout.photoRatio

            ZStack {
                Color.appGreen

                if showsGrid {
                    GridLines()
                }

                ConfettiLayer()

                content
                    .frame(width: side, height: side)
                    .overlay(alignment: .top) {
                        hat(side: side)
                    }
            }
            .frame(width: proxy.size.width, height: proxy.size.height)
        }
        .ignoresSafeArea()
    }

    private func hat(side: CGFloat) -> some View {
        Image(hatImageName)
            .resizable()
            .scaledToFit()
            .frame(width: side * CelebrationLayout.hatWidth,
                   height: side * CelebrationLayout.hatHeight)
            .offset(x: side * CelebrationLayout.hatOffsetX,
                    y: -side * CelebrationLayout.hatOffsetY)
    }
}

/// Used when there is no photo yet: `CelebrationView()`.
extension CelebrationView where Content == EmptyView {
    init(hatImageName: String = "party_hat", showsGrid: Bool = true) {
        self.init(hatImageName: hatImageName, showsGrid: showsGrid) { EmptyView() }
    }
}

// MARK: - Layout

private enum CelebrationLayout {
    /// Photo size as a fraction of the shorter screen side.
    static let photoRatio: CGFloat = 0.36
    /// Hat size and position, as a fraction of the photo size.
    static let hatWidth: CGFloat = 0.56
    static let hatHeight: CGFloat = 0.85
    static let hatOffsetX: CGFloat = 0.09
    static let hatOffsetY: CGFloat = 0.66
}

// MARK: - Settings

private enum ConfettiStyle {
    /// Higher number = fewer pieces. (Screen area divided by this.)
    static let areaPerPiece: CGFloat = 12_000
    /// Fall speed in points per second (before scaling to the screen size).
    static let fallSpeed: ClosedRange<CGFloat> = 12...30
    /// Spin speed in degrees per second.
    static let spinSpeed: ClosedRange<Double> = -40...40
    /// Side-to-side sway: distance in points and speed.
    static let swayDistance: ClosedRange<CGFloat> = 6...14
    static let swaySpeed: ClosedRange<Double> = 0.6...1.4
    /// Piece size in points (before scaling to the screen size).
    static let pieceSize: ClosedRange<CGFloat> = 8...15
    /// Design height the sizes above were made for.
    static let referenceHeight: CGFloat = 448
}

// MARK: - Background grid

private struct GridLines: View {
    var body: some View {
        Canvas { context, size in
            var path = Path()

            for i in 1..<10 {
                let x = size.width * CGFloat(i) / 10
                path.move(to: CGPoint(x: x, y: 0))
                path.addLine(to: CGPoint(x: x, y: size.height))
            }

            for j in 0..<3 {
                let y = size.height * (0.16 + 0.33 * CGFloat(j))
                path.move(to: CGPoint(x: 0, y: y))
                path.addLine(to: CGPoint(x: size.width, y: y))
            }

            context.stroke(path, with: .color(Color.appYellow), lineWidth: 2)
        }
        .allowsHitTesting(false)
    }
}

// MARK: - Confetti (animated)

private struct ConfettiLayer: View {
    var seed: UInt64 = 7

    private let palette: [Color] = [.appPink, .appBlue, .appYellow, .white, .appInk]

    var body: some View {
        TimelineView(.animation) { timeline in
            Canvas { context, size in
                let time = timeline.date.timeIntervalSinceReferenceDate
                let scale = size.height / ConfettiStyle.referenceHeight
                let margin = 20 * scale
                let travel = size.height + margin * 2
                let count = Int(size.width * size.height / ConfettiStyle.areaPerPiece)

                // Same seed = same pieces every frame, only time changes.
                var rng = SeededGenerator(seed: seed)

                for _ in 0..<count {
                    let baseX = CGFloat.random(in: 0...size.width, using: &rng)
                    let baseY = CGFloat.random(in: 0..<travel, using: &rng)
                    let s = CGFloat.random(in: ConfettiStyle.pieceSize, using: &rng) * scale
                    let startAngle = Double.random(in: 0..<360, using: &rng)
                    let kind = Int.random(in: 0..<4, using: &rng)
                    let color = palette.randomElement(using: &rng) ?? .white
                    let fall = CGFloat.random(in: ConfettiStyle.fallSpeed, using: &rng) * scale
                    let spin = Double.random(in: ConfettiStyle.spinSpeed, using: &rng)
                    let sway = CGFloat.random(in: ConfettiStyle.swayDistance, using: &rng) * scale
                    let swaySpeed = Double.random(in: ConfettiStyle.swaySpeed, using: &rng)

                    let y = (baseY + fall * CGFloat(time)).truncatingRemainder(dividingBy: travel) - margin
                    let x = baseX + sway * CGFloat(sin(time * swaySpeed + startAngle))
                    let angle = startAngle + spin * time

                    var piece = context
                    piece.translateBy(x: x, y: y)
                    piece.rotate(by: .degrees(angle))
                    piece.fill(shape(kind: kind, size: s), with: .color(color))
                }
            }
        }
        .allowsHitTesting(false)
    }

    private func shape(kind: Int, size s: CGFloat) -> Path {
        switch kind {
        case 0:
            return Path(ellipseIn: CGRect(x: -s / 2, y: -s / 2, width: s, height: s))
        case 1:
            return Path(
                roundedRect: CGRect(x: -s, y: -s / 3, width: s * 2, height: s * 0.66),
                cornerRadius: 2
            )
        case 2:
            var triangle = Path()
            triangle.move(to: CGPoint(x: 0, y: -s / 2))
            triangle.addLine(to: CGPoint(x: s / 2, y: s / 2))
            triangle.addLine(to: CGPoint(x: -s / 2, y: s / 2))
            triangle.closeSubpath()
            return triangle
        default:
            return Path(CGRect(x: -s / 2, y: -s / 2, width: s, height: s))
        }
    }
}

/// Same seed gives the same pieces on every frame.
private struct SeededGenerator: RandomNumberGenerator {
    private var state: UInt64

    init(seed: UInt64) {
        state = seed
    }

    mutating func next() -> UInt64 {
        state &+= 0x9E37_79B9_7F4A_7C15
        var z = state
        z = (z ^ (z >> 30)) &* 0xBF58_476D_1CE4_E5B9
        z = (z ^ (z >> 27)) &* 0x94D0_49BB_1331_11EB
        return z ^ (z >> 31)
    }
}

#Preview(traits: .landscapeLeft) {
    CelebrationView()
}
