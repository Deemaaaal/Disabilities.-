import SwiftUI

/// "Celebration 2 · أحسنت": green background, yellow grid,
/// the child's avatar in the middle and four clapping hands around it.
///
/// Usage:
///     Celebration2View()                                   // empty avatar
///     Celebration2View(avatar: Image(uiImage: childImage)) // with the child's photo
struct Celebration2View: View {

    // MARK: Layout

    private enum Layout {
        /// Avatar diameter as a fraction of the shorter screen side.
        static let avatarRatio: CGFloat = 0.36
        /// Hand width as a fraction of the shorter screen side.
        static let handWidthRatio: CGFloat = 0.22

        /// Grid: vertical lines start at 10.5% and repeat every 10% (9 lines).
        static let verticalStart: CGFloat = 0.105
        static let verticalStep: CGFloat = 0.10
        static let verticalCount = 9
        /// Grid: horizontal lines start at 16% and repeat every 33% (3 lines).
        static let horizontalStart: CGFloat = 0.16
        static let horizontalStep: CGFloat = 0.33
        static let horizontalCount = 3
        static let gridLineWidth: CGFloat = 2

        /// Hand positions (x, y as a fraction of the screen), rotation in degrees.
        static let hands: [ClapHand] = [
            ClapHand(x: 0.72, y: 0.19, rotation: 25,  isMirrored: false),  // top right
            ClapHand(x: 0.16, y: 0.40, rotation: -10, isMirrored: true),   // middle left
            ClapHand(x: 0.21, y: 0.79, rotation: -30, isMirrored: false),  // bottom left
            ClapHand(x: 0.79, y: 0.68, rotation: 5,   isMirrored: true)    // middle right
        ]
    }

    // MARK: Input

    private let avatar: Image?
    private let handsImageName: String
    private let showsGrid: Bool

    init(avatar: Image? = nil,
         handsImageName: String = "clapping_hands",
         showsGrid: Bool = true) {
        self.avatar = avatar
        self.handsImageName = handsImageName
        self.showsGrid = showsGrid
    }

    // MARK: Body

    var body: some View {
        GeometryReader { proxy in
            let size = proxy.size
            let unit = min(size.width, size.height)

            ZStack {
                Color.appGreen

                if showsGrid {
                    grid
                }

                ForEach(Array(Layout.hands.enumerated()), id: \.offset) { _, hand in
                    handView(hand, width: unit * Layout.handWidthRatio)
                        .position(x: size.width * hand.x, y: size.height * hand.y)
                }

                ChildAvatarView(image: avatar)
                    .frame(width: unit * Layout.avatarRatio,
                           height: unit * Layout.avatarRatio)
            }
            .frame(width: size.width, height: size.height)
        }
        .ignoresSafeArea()
    }

    // MARK: Parts

    private func handView(_ hand: ClapHand, width: CGFloat) -> some View {
        Image(handsImageName)
            .resizable()
            .scaledToFit()
            .frame(width: width)
            .scaleEffect(x: hand.isMirrored ? -1 : 1, y: 1)
            .rotationEffect(.degrees(hand.rotation))
            .accessibilityHidden(true)
    }

    private var grid: some View {
        Canvas { context, size in
            var path = Path()

            for i in 0..<Layout.verticalCount {
                let x = size.width * (Layout.verticalStart + Layout.verticalStep * CGFloat(i))
                path.move(to: CGPoint(x: x, y: 0))
                path.addLine(to: CGPoint(x: x, y: size.height))
            }

            for j in 0..<Layout.horizontalCount {
                let y = size.height * (Layout.horizontalStart + Layout.horizontalStep * CGFloat(j))
                path.move(to: CGPoint(x: 0, y: y))
                path.addLine(to: CGPoint(x: size.width, y: y))
            }

            context.stroke(path, with: .color(.appYellow), lineWidth: Layout.gridLineWidth)
        }
        .allowsHitTesting(false)
    }
}

// MARK: - Model

/// One clapping hand: position, rotation and whether it is flipped horizontally.
private struct ClapHand {
    let x: CGFloat
    let y: CGFloat
    let rotation: Double
    let isMirrored: Bool
}

// MARK: - Preview

#Preview(traits: .landscapeLeft) {
    Celebration2View()
}
