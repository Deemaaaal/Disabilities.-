import SwiftUI

// Works for any number of pictures
struct GridView: View {
    let pictures: [Picture]
    let highlighted: Int
    let color: Color

    private var columns: Int { pictures.count <= 4 ? 2 : 3 }

    var body: some View {
        VStack(spacing: 24) {
            ForEach(Array(stride(from: 0, to: pictures.count, by: columns)), id: \.self) { start in
                HStack(spacing: 24) {
                    ForEach(start..<(start + columns), id: \.self) { index in
                        tile(index)
                    }
                }
            }
        }
        .padding(24)
    }

    private func tile(_ index: Int) -> some View {
        MediaBox {
            if index < pictures.count {
                PictureView(picture: pictures[index], color: color)
                    .padding(16)
            }
        }
        .overlay {
            RoundedRectangle(cornerRadius: 24)
                .stroke(color, lineWidth: 12)
                .opacity(index == highlighted ? 1 : 0)
        }
    }
}
