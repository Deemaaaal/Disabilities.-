import SwiftUI
import UIKit

/// Round avatar for the child's photo, with a yellow ring.
struct ChildAvatarView: View {
    var uiImage: UIImage? = nil

    var body: some View {
        GeometryReader { proxy in
            let diameter = min(proxy.size.width, proxy.size.height)

            ZStack {
                Circle().fill(Color.appYellow)
                Circle()
                    .fill(Color.appSky)
                    .overlay {
                        if let uiImage {
                            Image(uiImage: uiImage).resizable().scaledToFill()
                        }
                    }
                    .clipShape(Circle())
                    .padding(diameter * 0.06)
            }
            .frame(width: diameter, height: diameter)
            .position(x: proxy.size.width / 2, y: proxy.size.height / 2)
        }
        .aspectRatio(1, contentMode: .fit)
    }
}
