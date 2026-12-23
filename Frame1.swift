import SwiftUI

struct Frame1: View {
    var body: some View {
        GeometryReader { geo in
            let scale = min(geo.size.width / 1180, geo.size.height / 820)

            ZStack {
                panel(x: 32, y: 32, width: 1116, height: 756,
                      radius: 36, color: Color(red: 0x99 / 255, green: 0xCC / 255, blue: 0x72 / 255))

                panel(x: 64, y: 396, width: 1052, height: 360,
                      radius: 32, color: Color(red: 0xBF / 255, green: 0xE5 / 255, blue: 0xA2 / 255))

                window("pinkToothbrush", width: 332, height: 252)
                    .position(x: 590, y: 246)

                Button {
                    print("blueToothbrush")
                } label: {
                    window("blueToothbrush", width: 316, height: 240)
                }
                .buttonStyle(J1PressStyle())
                .position(x: 250, y: 576)

                Button {
                    print("toothpaste")
                } label: {
                    window("toothpaste", width: 316, height: 240)
                }
                .buttonStyle(J1PressStyle())
                .position(x: 590, y: 576)

                Button {
                    print("handSoap")
                } label: {
                    window("handSoap", width: 316, height: 240)
                }
                .buttonStyle(J1PressStyle())
                .position(x: 930, y: 576)
            }
            .frame(width: 1180, height: 820)
            .environment(\.layoutDirection, .leftToRight)
            .scaleEffect(scale)
            .frame(width: geo.size.width, height: geo.size.height)
        }
        .background(Color.white)
        .ignoresSafeArea()
    }

    private func panel(x: CGFloat, y: CGFloat, width: CGFloat, height: CGFloat,
                       radius: CGFloat, color: Color) -> some View {
        RoundedRectangle(cornerRadius: radius, style: .continuous)
            .fill(color)
            .frame(width: width, height: height)
            .position(x: x + width / 2, y: y + height / 2)
    }

    private func window(_ imageName: String, width: CGFloat, height: CGFloat) -> some View {
        let border: CGFloat = 8
        let radius: CGFloat = 32

        return ZStack {
            RoundedRectangle(cornerRadius: radius, style: .continuous)
                .fill(Color.white)
                .shadow(color: .black.opacity(0.10), radius: 8, x: 0, y: 4)

            Image(imageName)
                .resizable()
                .scaledToFill()
                .frame(width: width - border * 2, height: height - border * 2)
                .clipShape(RoundedRectangle(cornerRadius: radius - border, style: .continuous))
        }
        .frame(width: width, height: height)
        .contentShape(RoundedRectangle(cornerRadius: radius, style: .continuous))
    }
}

private struct J1PressStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.94 : 1)
            .animation(.easeOut(duration: 0.15), value: configuration.isPressed)
    }
}

#Preview(traits: .landscapeLeft) {
    Frame1()
}
