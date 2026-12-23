import SwiftUI

struct Frame2: View {
    var objectImage: String = ""
    var options: [String] = ["", "", ""]
    var correctImage: String = ""

    @State private var solved = false

    var body: some View {
        GeometryReader { geo in
            let scale = min(geo.size.width / 1180, geo.size.height / 820)

            ZStack {
                box(x: 32, y: 32, width: 1116, height: 756, radius: 36,
                    color: Color(red: 0x99 / 255, green: 0xCC / 255, blue: 0x72 / 255))

                box(x: 64, y: 396, width: 1052, height: 360, radius: 32,
                    color: Color(red: 0xBF / 255, green: 0xE5 / 255, blue: 0xA2 / 255))

                box(x: 260, y: 120, width: 660, height: 252, radius: 32, color: .white)

                photo(objectImage, width: 312, height: 236)
                    .position(x: 424, y: 246)

                if solved {
                    photo(correctImage, width: 312, height: 236)
                        .position(x: 756, y: 246)
                }

                ForEach(0..<options.count, id: \.self) { index in
                    Button {
                        if !correctImage.isEmpty && options[index] == correctImage {
                            solved = true
                        }
                    } label: {
                        optionCard(options[index])
                    }
                    .buttonStyle(PressableCard())
                    .position(x: 250 + CGFloat(index) * 340, y: 576)
                }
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

    @ViewBuilder
    private func photo(_ name: String, width: CGFloat, height: CGFloat) -> some View {
        if !name.isEmpty {
            Image(name)
                .resizable()
                .scaledToFill()
                .frame(width: width, height: height)
                .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
        }
    }

    private func optionCard(_ name: String) -> some View {
        ZStack {
            RoundedRectangle(cornerRadius: 32, style: .continuous)
                .fill(Color.white)
                .shadow(color: .black.opacity(0.10), radius: 8, x: 0, y: 4)

            photo(name, width: 300, height: 224)
        }
        .frame(width: 316, height: 240)
    }
}

struct PressableCard: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.94 : 1)
            .animation(.easeOut(duration: 0.15), value: configuration.isPressed)
    }
}

#Preview(traits: .landscapeLeft) {
    Frame2()
}
