import SwiftUI

struct AvatarPickerView: View {
    var onPick: (UIImage, Gender) -> Void
    @Environment(\.dismiss) private var dismiss
    private let avatars = (try? DataLoader.load())?.avatars

    var body: some View {
        VStack(spacing: 32) {
            Text("شخصيات جاهزة").font(.pageTitle)
            HStack(spacing: 40) {
                avatar(.boy, avatars?.boy.first)
                avatar(.girl, avatars?.girl.first)
            }
            Button("إلغاء") { dismiss() }.font(.heading)
        }
        .foregroundStyle(Color.appInk)
        .padding(32)
        .environment(\.layoutDirection, .rightToLeft)
    }

    private func avatar(_ gender: Gender, _ name: String?) -> some View {
        let image = name.flatMap { DataLoader.fileURL($0) }.flatMap { UIImage(contentsOfFile: $0.path) }

        return Button {
            guard let image else { return }
            onPick(image, gender)
            dismiss()
        } label: {
            VStack(spacing: 14) {
                ChildAvatarView(uiImage: image).frame(width: 180, height: 180)
                Text(gender.rawValue).font(.heading)
            }
        }
        .buttonStyle(.plain)
    }
}
