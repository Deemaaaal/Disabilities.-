import SwiftUI

/// Encouragement screen shown after a good answer.
/// Pass the child's photo as `avatar`; leave it nil to show an empty avatar.
struct CelebrationView: View {
    private let avatar: Image?
    private let hatImageName: String
    private let showsGrid: Bool

    init(
        avatar: Image? = nil,
        hatImageName: String = "party_hat",
        showsGrid: Bool = true
    ) {
        self.avatar = avatar
        self.hatImageName = hatImageName
        self.showsGrid = showsGrid
    }

    var body: some View {
        GeometryReader { proxy in
            let side = min(proxy.size.width, proxy.size.height) * 0.36

            ZStack {
                Color.appGreen

                if showsGrid {
                    GridLines()
                }

                ConfettiLayer()

                ChildAvatarView(image: avatar)
                    .frame(width: side, height: side)
                    .overlay(alignment: .top) {
                        Image(hatImageName)
                            .resizable()
                            .scaledToFit()
                            .frame(width: side * 0.56, height: side * 0.85)
                            .offset(x: side * 0.09, y: -side * 0.66)
                    }
            }
            .frame(width: proxy.size.width, height: proxy.size.height)
        }
        .ignoresSafeArea()
    }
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
    }
}

// MARK: - Confetti

private struct ConfettiLayer: View {
    var seed: UInt64 = 7

    private let palette: [Color] = [.appPink, .appBlue, .appYellow, .white, .appInk]

    var body: some View {
        Canvas { context, size in
            var rng = SeededGenerator(seed: seed)
            let scale = size.height / 448
            let count = Int(size.width * size.height / 2800)

            for _ in 0..<count {
                let x = CGFloat.random(in: 0...size.width, using: &rng)
                let y = CGFloat.random(in: 0...size.height, using: &rng)
                let s = CGFloat.random(in: 8...15, using: &rng) * scale
                let angle = Double.random(in: 0..<360, using: &rng)
                let kind = Int.random(in: 0..<4, using: &rng)
                let color = palette.randomElement(using: &rng) ?? .white

                var piece = context
                piece.translateBy(x: x, y: y)
                piece.rotate(by: .degrees(angle))

                let path: Path
                switch kind {
                case 0:
                    path = Path(ellipseIn: CGRect(x: -s / 2, y: -s / 2, width: s, height: s))
                case 1:
                    path = Path(
                        roundedRect: CGRect(x: -s, y: -s / 3, width: s * 2, height: s * 0.66),
                        cornerRadius: 2
                    )
                case 2:
                    var triangle = Path()
                    triangle.move(to: CGPoint(x: 0, y: -s / 2))
                    triangle.addLine(to: CGPoint(x: s / 2, y: s / 2))
                    triangle.addLine(to: CGPoint(x: -s / 2, y: s / 2))
                    triangle.closeSubpath()
                    path = triangle
                default:
                    path = Path(CGRect(x: -s / 2, y: -s / 2, width: s, height: s))
                }

                piece.fill(path, with: .color(color))
            }
        }
        .allowsHitTesting(false)
    }
}

/// Same seed gives the same confetti layout on every redraw.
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
