import SwiftUI
import PhotosUI

/// Screens 1 and 1b: the child's photo, name and gender.
struct RegistrationView: View {
    @Bindable var profile: ChildProfile
    var onNext: () -> Void
    @State private var source: Source?
    @State private var libraryItem: PhotosPickerItem?

    enum Source { case library, camera, files }

    var body: some View {
        VStack(spacing: 0) {
            PatternHeader {
                Menu {
                    Button("مكتبة الصور", systemImage: "photo.on.rectangle") { source = .library }
                    Button("التقاط صورة", systemImage: "camera") { source = .camera }
                        .disabled(!UIImagePickerController.isSourceTypeAvailable(.camera))
                    Button("اختيار ملف", systemImage: "folder") { source = .files }
                } label: { PhotoRing(photo: profile.photo) }
                .accessibilityLabel(profile.photo == nil ? "إضافة صورة الطفل" : "تغيير صورة الطفل")
            }

            VStack(alignment: .leading, spacing: 14) {
                Text("اضغط لإضافة صورة").font(.hint).foregroundStyle(Color.muted).frame(maxWidth: .infinity)
                Text("الاسم").font(.heading)
                HStack {
                    Image(systemName: "person").font(.icon).foregroundStyle(Color.leaf)
                    TextField("اسم الطفل", text: $profile.name)
                }
                .padding(.horizontal, 22).frame(height: 64).panel()
                Text("الجنس").font(.heading).padding(.top, 10)
                HStack(spacing: 16) {
                    ForEach(Gender.allCases, id: \.self) { g in
                        Tile(on: profile.gender == g, action: { profile.gender = g }) {
                            Text(g.rawValue).font(.choice).frame(height: 100)
                        }
                    }
                }
                Button(action: onNext) { Text("التالي ") + Text(Image(systemName: "arrow.left")) }
                    .buttonStyle(PrimaryButton())
                    .disabled(!profile.canContinue).opacity(profile.canContinue ? 1 : 0.5)
                    .padding(.top, 36)
            }
            .foregroundStyle(Color.navy)
            .frame(maxWidth: 640).padding(32)
            Spacer()
        }
        .ignoresSafeArea(edges: .top)
        .photosPicker(isPresented: binding(.library), selection: $libraryItem, matching: .images)
        .task(id: libraryItem) {
            if let data = try? await libraryItem?.loadTransferable(type: Data.self) { profile.photo = UIImage(data: data) }
        }
        .fullScreenCover(isPresented: binding(.camera)) { CameraPicker { profile.photo = $0 }.ignoresSafeArea() }
        .fileImporter(isPresented: binding(.files), allowedContentTypes: [.image]) { result in
            guard let url = try? result.get(), url.startAccessingSecurityScopedResource() else { return }
            defer { url.stopAccessingSecurityScopedResource() }
            if let data = try? Data(contentsOf: url) { profile.photo = UIImage(data: data) }
        }
    }

    private func binding(_ s: Source) -> Binding<Bool> {
        Binding { source == s } set: { if !$0 { source = nil } }
    }
}

private struct CameraPicker: UIViewControllerRepresentable {
    var onPick: (UIImage) -> Void

    func makeUIViewController(context: Context) -> UIImagePickerController {
        let picker = UIImagePickerController()
        picker.sourceType = .camera
        picker.delegate = context.coordinator
        return picker
    }

    func updateUIViewController(_: UIImagePickerController, context: Context) {}
    func makeCoordinator() -> Coordinator { Coordinator(onPick: onPick) }

    final class Coordinator: NSObject, UIImagePickerControllerDelegate, UINavigationControllerDelegate {
        let onPick: (UIImage) -> Void
        init(onPick: @escaping (UIImage) -> Void) { self.onPick = onPick }

        func imagePickerController(_ picker: UIImagePickerController, didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey: Any]) {
            if let image = info[.originalImage] as? UIImage { onPick(image) }
            picker.dismiss(animated: true)
        }
    }
}
