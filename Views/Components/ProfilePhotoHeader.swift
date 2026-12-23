import SwiftUI

/// Green header with decorations and the child's photo in a yellow ring.
/// Used on registration (tappable) and settings (display only).
struct ProfilePhotoHeader<Photo: View>: View {
    @ViewBuilder var photo: () -> Photo

    var body: some View {
        ZStack {
            Color.appGreen
            HeaderDecorations()
            photo()
                .offset(y: 4)
        }
        .frame(height: 268)
        .clipped()
    }
}

/// The white circle with a yellow ring. Shows the photo, or a camera icon.
struct PhotoCircle: View {
    var image: Image?

    var body: some View {
        ZStack {
            Circle().fill(Color.white)
            if let image {
                image
                    .resizable()
                    .scaledToFill()
                    .clipShape(Circle())
            } else {
                Image(systemName: "camera")
                    .font(.system(size: 48, weight: .medium))
                    .foregroundStyle(Color.appYellow)
            }
        }
        .frame(width: 186, height: 186)
        .overlay(Circle().stroke(Color.appYellow, lineWidth: 10))
    }
}
