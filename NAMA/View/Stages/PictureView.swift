import SwiftUI

// One image, with an optional ring around a place in it
struct PictureView: View {
    let picture: Picture
    let color: Color

    var body: some View {
        if let url = DataLoader.fileURL(picture.image),
           let image = UIImage(contentsOfFile: url.path) {
            // every picture fills the same 4:3 shape, wide ones lose a bit of their sides
            Color.clear
                .aspectRatio(4.0 / 3.0, contentMode: .fit)
                .overlay { Image(uiImage: image).resizable().scaledToFill().allowsHitTesting(false) }
                .clipShape(RoundedRectangle(cornerRadius: 24)) // rounded corners
                .overlay {
                    if let ring = picture.highlight {
                        GeometryReader { frame in
                            Circle()
                                .stroke(color, lineWidth: 10)
                                .frame(width: frame.size.width * ring.size,
                                       height: frame.size.width * ring.size)
                                .position(x: frame.size.width * ring.x,
                                          y: frame.size.height * ring.y)
                        }
                    }
                }
        } else {
            // placeholder until you add the image
            Text(picture.image)
                .foregroundColor(.gray)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
    }
}
