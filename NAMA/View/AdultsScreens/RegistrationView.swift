import SwiftUI
import PhotosUI

/// Screens 1 and 1b: the child's photo, name, gender and level.
struct RegistrationView: View {
    @Bindable var profile: ChildProfile
    var isEditing = false
    var onNext: () -> Void
    @State private var source: Source?
    @State private var libraryItem: PhotosPickerItem?

    enum Source { case library, camera, files, ready }

    var body: some View {
        ScrollView {
            PatternHeader {
                Menu {
                    Button("مكتبة الصور", systemImage: "photo.on.rectangle") { source = .library }
                    Button("التقاط صورة", systemImage: "camera") { source = .camera }
                        .disabled(!UIImagePickerController.isSourceTypeAvailable(.camera))
                    Button("اختيار ملف", systemImage: "folder") { source = .files }
                    Button("شخصيات جاهزة", systemImage: "person.crop.square") { source = .ready }
                } label: { PhotoRing(photo: profile.photo) }
                .accessibilityLabel(profile.photo == nil ? "إضافة صورة الطفل" : "تغيير صورة الطفل")
            }

            VStack(alignment: .leading, spacing: 14) {
                Text("اضغط لإضافة صورة").font(.hint).foregroundStyle(Color.appSub).frame(maxWidth: .infinity)
                Text("الاسم").font(.heading)
                HStack {
                    Image(systemName: "person").font(.icon).foregroundStyle(Color.appGreen)
                    TextField("اسم الطفل", text: $profile.name)
                }
                .padding(.horizontal, 22).frame(minHeight: 64).panel()
                if !profile.name.isEmpty && !profile.nameIsValid {
                    Text("اكتب الاسم بحروف عربية فقط، بدون أرقام أو رموز").font(.itemName).foregroundStyle(Color.appRed)
                }
                choice("الجنس", Gender.allCases, $profile.gender)
                choice("المستوى", Level.allCases, $profile.level,
                       note: "هذا مستوى الأنشطة خلال التعلّم: المستوى الأول بخيارين، والمستوى الثاني بثلاثة خيارات")
                Text(profile.missing.isEmpty ? " " : "المطلوب: " + profile.missing.joined(separator: "، "))
                    .font(.itemName).foregroundStyle(Color.appSub).frame(maxWidth: .infinity)
                Button(action: onNext) { isEditing ? Text("حفظ") : Text("التالي \(Image(systemName: "arrow.left"))") }
                    .buttonStyle(PrimaryButton())
                    .disabled(!profile.missing.isEmpty).opacity(profile.missing.isEmpty ? 1 : 0.5)
            }
            .foregroundStyle(Color.appInk)
            .frame(maxWidth: 640).padding(.horizontal, 32).padding(.vertical, 16)
        }
        .scrollBounceBehavior(.basedOnSize)
        .ignoresSafeArea(edges: .top)
        .photosPicker(isPresented: binding(.library), selection: $libraryItem, matching: .images)
        .task(id: libraryItem) {
            if let data = try? await libraryItem?.loadTransferable(type: Data.self) { profile.photo = UIImage(data: data) }
        }
        .fullScreenCover(isPresented: binding(.camera)) { CameraPicker { profile.photo = $0 }.ignoresSafeArea() }
        .sheet(isPresented: binding(.ready)) {
            AvatarPickerView { image, gender in
                profile.photo = image
                if profile.gender == nil { profile.gender = gender }
            }
        }
        .fileImporter(isPresented: binding(.files), allowedContentTypes: [.image]) { result in
            guard let url = try? result.get(), url.startAccessingSecurityScopedResource() else { return }
            defer { url.stopAccessingSecurityScopedResource() }
            if let data = try? Data(contentsOf: url) { profile.photo = UIImage(data: data) }
        }
    }

    /// A title with a row of tiles; tapping one selects it.
    private func choice<T: RawRepresentable<String> & Hashable>(_ title: String, _ options: [T], _ picked: Binding<T?>, note: String? = nil) -> some View {
        VStack(alignment: .leading, spacing: 14) {
            Text(title).font(.heading)
            if let note {
                Text(note).font(.itemName).foregroundStyle(Color.appSub)
            }
            HStack(spacing: 16) {
                ForEach(options, id: \.self) { option in
                    Tile(on: picked.wrappedValue == option, action: { picked.wrappedValue = option }) {
                        Text(option.rawValue).font(.choice).frame(minHeight: 80)
                    }
                }
            }
        }
        .padding(.top, 6)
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
