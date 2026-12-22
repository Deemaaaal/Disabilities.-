import SwiftUI

/// The household objects the child learns, with their Arabic names.
enum HomeItem: String, CaseIterable, Identifiable {
    case toothbrush
    case soap
    case toothpaste

    var id: String { rawValue }

    var title: String {
        switch self {
        case .toothbrush: "فرشاة الأسنان"
        case .soap: "الصابون"
        case .toothpaste: "معجون الأسنان"
        }
    }
}

/// Flat drawings in the app's style: navy outlines, team colors.
struct ItemArt: View {
    let item: HomeItem
    var size: CGFloat = 80

    var body: some View {
        Group {
            switch item {
            case .toothbrush: ToothbrushArt()
            case .soap: SoapArt()
            case .toothpaste: ToothpasteArt()
            }
        }
        .frame(width: size, height: size)
        // Drawings keep their Sketch orientation in the right-to-left app.
        .environment(\.layoutDirection, .leftToRight)
        .accessibilityHidden(true)
    }
}

private let outline = AppColor.navy
private let lineWidth: CGFloat = 2.5

private struct ToothbrushArt: View {
    var body: some View {
        GeometryReader { geo in
            let s = geo.size.width / 100
            ZStack {
                Capsule()
                    .fill(AppColor.blue)
                    .overlay(Capsule().stroke(outline, lineWidth: lineWidth))
                    .frame(width: 70 * s, height: 11 * s)
                    .offset(x: -12 * s)
                RoundedRectangle(cornerRadius: 5 * s)
                    .fill(.white)
                    .overlay(RoundedRectangle(cornerRadius: 5 * s).stroke(outline, lineWidth: lineWidth))
                    .frame(width: 26 * s, height: 14 * s)
                    .offset(x: 30 * s)
                HStack(spacing: 2 * s) {
                    ForEach(0..<3, id: \.self) { _ in
                        RoundedRectangle(cornerRadius: 2 * s)
                            .fill(AppColor.green)
                            .overlay(RoundedRectangle(cornerRadius: 2 * s).stroke(outline, lineWidth: 2))
                            .frame(width: 6 * s, height: 13 * s)
                    }
                }
                .offset(x: 30 * s, y: -13 * s)
            }
            .rotationEffect(.degrees(-38))
            .frame(width: geo.size.width, height: geo.size.height)
        }
    }
}

private struct SoapArt: View {
    var body: some View {
        GeometryReader { geo in
            let s = geo.size.width / 100
            ZStack {
                RoundedRectangle(cornerRadius: 16 * s)
                    .fill(AppColor.pink)
                    .overlay(RoundedRectangle(cornerRadius: 16 * s).stroke(outline, lineWidth: lineWidth))
                    .frame(width: 74 * s, height: 38 * s)
                    .offset(y: 14 * s)
                Capsule()
                    .fill(.white)
                    .frame(width: 30 * s, height: 4 * s)
                    .offset(x: -10 * s, y: 8 * s)
                bubble(10 * s).offset(x: 4 * s, y: -18 * s)
                bubble(15 * s).offset(x: 16 * s, y: -20 * s)
                bubble(9 * s).offset(x: 28 * s, y: -32 * s)
            }
            .frame(width: geo.size.width, height: geo.size.height)
        }
    }

    private func bubble(_ d: CGFloat) -> some View {
        Circle()
            .fill(.white)
            .overlay(Circle().stroke(outline, lineWidth: 2))
            .frame(width: d, height: d)
    }
}

private struct ToothpasteArt: View {
    var body: some View {
        GeometryReader { geo in
            let s = geo.size.width / 100
            ZStack {
                RoundedRectangle(cornerRadius: 2 * s)
                    .fill(Color(hex: 0xB9BFCE))
                    .overlay(RoundedRectangle(cornerRadius: 2 * s).stroke(outline, lineWidth: 2))
                    .frame(width: 7 * s, height: 34 * s)
                    .offset(x: -36 * s)
                TubeBody()
                    .fill(.white)
                    .overlay(
                        TubeBody()
                            .fill(AppColor.blue)
                            .mask(Rectangle().frame(width: 24 * s).offset(x: -6 * s))
                    )
                    .overlay(TubeBody().stroke(outline, lineWidth: lineWidth))
                    .frame(width: 64 * s, height: 34 * s)
                    .offset(x: -1 * s)
                RoundedRectangle(cornerRadius: 3 * s)
                    .fill(AppColor.pink)
                    .overlay(RoundedRectangle(cornerRadius: 3 * s).stroke(outline, lineWidth: 2))
                    .frame(width: 13 * s, height: 18 * s)
                    .offset(x: 38 * s)
            }
            .rotationEffect(.degrees(-10))
            .frame(width: geo.size.width, height: geo.size.height)
        }
    }
}

/// Tube that narrows toward the cap.
private struct TubeBody: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.minX, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.minY + rect.height * 0.22))
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY - rect.height * 0.22))
        path.addLine(to: CGPoint(x: rect.minX, y: rect.maxY))
        path.closeSubpath()
        return path
    }
}

#Preview {
    HStack {
        ForEach(HomeItem.allCases) { ItemArt(item: $0, size: 110) }
    }
}
