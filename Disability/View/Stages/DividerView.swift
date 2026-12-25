import SwiftUI

// Full-screen break between stages, with decorations that move in place
struct DividerView: View {
    let divide: Divide

    var body: some View {
        GeometryReader { screen in
            let size = screen.size
            ZStack {
                Color(hex: divide.background)

                // the square-paper lines
                Path { path in
                    for x in stride(from: size.width * 0.1, to: size.width, by: size.width * 0.1) {
                        path.move(to: CGPoint(x: x, y: 0))
                        path.addLine(to: CGPoint(x: x, y: size.height))
                    }
                    for y in stride(from: size.height * 0.16, to: size.height, by: size.height * 0.335) {
                        path.move(to: CGPoint(x: 0, y: y))
                        path.addLine(to: CGPoint(x: size.width, y: y))
                    }
                }
                .stroke(Color(hex: divide.grid), lineWidth: 3)

                ForEach(divide.items, id: \.image) { item in
                    MovingDecoration(item: item)
                        .frame(width: size.width * item.width)
                        .position(x: size.width * item.x, y: size.height * item.y)
                }
            }
        }
        .ignoresSafeArea()
    }
}

struct MovingDecoration: View {
    let item: Decoration
    @State private var moved = false

    var body: some View {
        if let url = DataLoader.fileURL(item.image),
           let image = UIImage(contentsOfFile: url.path) {
            Image(uiImage: image)
                .resizable()
                .scaledToFit()
                .rotationEffect(.degrees(angle))
                .offset(y: item.motion == "bounce" && moved ? -20 : 0)
                .onAppear {
                    withAnimation(animation) { moved = true }
                }
        }
    }

    private var angle: Double {
        switch item.motion {
        case "spin": return moved ? 360 : 0
        case "wiggle": return moved ? 5 : -5
        default: return 0
        }
    }

    private var animation: Animation {
        item.motion == "spin"
            ? .linear(duration: 4).repeatForever(autoreverses: false)
            : .easeInOut(duration: 0.8).repeatForever(autoreverses: true)
    }
}

#Preview(traits: .landscapeLeft) {
    if let data = try? DataLoader.load() {
        DividerView(divide: data.divider)
    } else {
        Text("Couldn't load appData.json")
    }
}
