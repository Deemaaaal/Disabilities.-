import SwiftUI

struct Frame3: View {
    var body: some View {
        GeometryReader { geo in
            let scale = min(geo.size.width / 1180, geo.size.height / 820)

            ZStack {
                box(x: 32, y: 32, width: 1116, height: 756, radius: 36,
                    color: Color(red: 0x99 / 255, green: 0xCC / 255, blue: 0x72 / 255))

                box(x: 244, y: 96, width: 692, height: 628, radius: 32,
                    color: Color(red: 0xBF / 255, green: 0xE5 / 255, blue: 0xA2 / 255))
            }
            .frame(width: 1180, height: 820)
            .environment(\.layoutDirection, .leftToRight)
            .scaleEffect(scale)
            .frame(width: geo.size.width, height: geo.size.height)
        }
        .background(Color.white)
        .ignoresSafeArea()
    }

    private func box(x: CGFloat, y: CGFloat, width: CGFloat, height: CGFloat,
                     radius: CGFloat, color: Color) -> some View {
        RoundedRectangle(cornerRadius: radius, style: .continuous)
            .fill(color)
            .frame(width: width, height: height)
            .position(x: x + width / 2, y: y + height / 2)
    }
}

#Preview(traits: .landscapeLeft) {
    Frame3()
}
