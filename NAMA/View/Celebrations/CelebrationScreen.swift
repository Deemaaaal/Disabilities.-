import SwiftUI

struct CelebrationScreen: View {
    let number: Int
    let photo: UIImage?

    var body: some View {
        switch number {
        case 1:
            CelebrationView { ChildAvatarView(uiImage: photo) }
        case 2:
            Celebration2View()
                .overlay { ChildAvatarView(uiImage: photo).frame(width: 280, height: 280) }
        case 3:
            Celebration3(photo: photo)
        default:
            Celebration4(photo: photo)
        }
    }
}
