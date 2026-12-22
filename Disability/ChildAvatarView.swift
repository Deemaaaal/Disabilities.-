import SwiftUI
#if canImport(UIKit)
import UIKit
#endif

/// Round avatar for the child's photo.
///
/// - Shows an empty light-blue circle when no photo is given.
/// - Shows the photo as soon as one is passed in.
///
/// Usage:
///     ChildAvatarView()                          // empty
///     ChildAvatarView(image: Image("child"))     // SwiftUI Image
///     ChildAvatarView(uiImage: uiImage)          // UIImage
///     ChildAvatarView(photoData: data)           // raw image data (JPEG/PNG)
struct ChildAvatarView: View {

    // MARK: Layout

    private enum Layout {
        /// Yellow ring thickness as a fraction of the avatar diameter.
        static let ringRatio: CGFloat = 0.06
    }

    // MARK: Input

    private let photo: Image?

    // MARK: Init

    init(image: Image? = nil) {
        photo = image
    }

    #if canImport(UIKit)
    init(uiImage: UIImage?) {
        photo = uiImage.map { Image(uiImage: $0) }
    }

    init(photoData: Data?) {
        let uiImage = photoData.flatMap { UIImage(data: $0) }
        self.init(uiImage: uiImage)
    }
    #endif

    // MARK: Body

    var body: some View {
        GeometryReader { proxy in
            let diameter = min(proxy.size.width, proxy.size.height)

            ZStack {
                Circle().fill(Color.appYellow)
                innerCircle.padding(diameter * Layout.ringRatio)
            }
            .frame(width: diameter, height: diameter)
            .position(x: proxy.size.width / 2, y: proxy.size.height / 2)
        }
        .aspectRatio(1, contentMode: .fit)
    }

    private var innerCircle: some View {
        Circle()
            .fill(Color.appSky)
            .overlay {
                if let photo {
                    photo
                        .resizable()
                        .scaledToFill()
                }
            }
            .clipShape(Circle())
    }
}

// MARK: - Preview

#Preview {
    ChildAvatarView()
        .frame(width: 220, height: 220)
        .padding()
        .background(Color.appGreen)
}
