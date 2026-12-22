import SwiftUI
import PhotosUI
import UniformTypeIdentifiers

/// Screens 1 and 1b: register the child (photo, name, gender).
struct RegistrationView: View {
    @Bindable var profile: ChildProfile
    var onNext: () -> Void

    @State private var showLibrary = false
    @State private var showCamera = false
    @State private var showFiles = false
    @State private var libraryItem: PhotosPickerItem?
    @FocusState private var nameFocused: Bool

    var body: some View {
        VStack(spacing: 0) {
            PatternHeader {
                photoMenu
            }

            ScrollView {
                VStack(alignment: .leading, spacing: 14) {
                    Text(profile.photo == nil ? "اضغط لإضافة صورة" : "اضغط لتغيير الصورة")
                        .font(AppFont.caption)
                        .foregroundStyle(AppColor.secondaryText)
                        .frame(maxWidth: .infinity)

                    fieldLabel("الاسم")
                    nameField

                    fieldLabel("الجنس")
                        .padding(.top, 10)
                    genderPicker

                    Button(action: onNext) {
                        Label("التالي", systemImage: "arrow.left")
                            .labelStyle(TrailingIconLabelStyle())
                    }
                    .buttonStyle(PrimaryButtonStyle())
                    .disabled(!profile.canContinue)
                    .opacity(profile.canContinue ? 1 : 0.5)
                    .padding(.top, 36)
                    .accessibilityHint(profile.canContinue ? "" : "أدخل اسم الطفل واختر الجنس أولاً")
                }
                .frame(maxWidth: 640)
                .padding(.horizontal, 32)
                .padding(.vertical, 24)
                .frame(maxWidth: .infinity)
            }
            .scrollDismissesKeyboard(.interactively)
        }
        .background(.white)
        .ignoresSafeArea(edges: .top)
        .photosPicker(isPresented: $showLibrary, selection: $libraryItem, matching: .images)
        .onChange(of: libraryItem) { _, item in
            Task { await loadLibraryPhoto(item) }
        }
        .fullScreenCover(isPresented: $showCamera) {
            CameraPicker { profile.photo = $0 }
                .ignoresSafeArea()
        }
        .fileImporter(isPresented: $showFiles, allowedContentTypes: [.image]) { result in
            loadFilePhoto(result)
        }
    }

    // MARK: Photo

    private var photoMenu: some View {
        Menu {
            Button("مكتبة الصور", systemImage: "photo.on.rectangle") { showLibrary = true }
            Button("التقاط صورة", systemImage: "camera") { showCamera = true }
                .disabled(!CameraPicker.isAvailable)
            Button("اختيار ملف", systemImage: "folder") { showFiles = true }
        } label: {
            PhotoRing(image: profile.photo.map(Image.init(uiImage:)))
        }
        .accessibilityLabel(profile.photo == nil ? "إضافة صورة الطفل" : "تغيير صورة الطفل")
    }

    private func loadLibraryPhoto(_ item: PhotosPickerItem?) async {
        guard let item,
              let data = try? await item.loadTransferable(type: Data.self),
              let image = UIImage(data: data) else { return }
        profile.photo = image
    }

    private func loadFilePhoto(_ result: Result<URL, Error>) {
        guard case .success(let url) = result else { return }
        let scoped = url.startAccessingSecurityScopedResource()
        defer { if scoped { url.stopAccessingSecurityScopedResource() } }
        if let data = try? Data(contentsOf: url), let image = UIImage(data: data) {
            profile.photo = image
        }
    }

    // MARK: Fields

    private func fieldLabel(_ text: String) -> some View {
        Text(text)
            .font(AppFont.body)
            .foregroundStyle(AppColor.navy)
            .accessibilityAddTraits(.isHeader)
    }

    private var nameField: some View {
        HStack(spacing: 14) {
            Image(systemName: "person")
                .font(.system(size: 22, weight: .medium))
                .foregroundStyle(AppColor.green)
                .accessibilityHidden(true)
            TextField("اسم الطفل", text: $profile.name)
                .font(.system(size: 17))
                .foregroundStyle(AppColor.navy)
                .focused($nameFocused)
                .submitLabel(.done)
                .textContentType(.givenName)
        }
        .padding(.horizontal, 22)
        .frame(height: 64)
        .background(AppColor.field, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
        .contentShape(Rectangle())
        .onTapGesture { nameFocused = true }
    }

    private var genderPicker: some View {
        HStack(spacing: 16) {
            ForEach(Gender.allCases) { gender in
                let selected = profile.gender == gender
                Button {
                    profile.gender = gender
                } label: {
                    Text(gender.title)
                        .font(.system(size: 26, weight: .bold))
                        .foregroundStyle(AppColor.navy)
                        .frame(maxWidth: .infinity, minHeight: 100)
                        .background(selected ? AppColor.green : AppColor.field,
                                    in: RoundedRectangle(cornerRadius: 18, style: .continuous))
                }
                .buttonStyle(.plain)
                .accessibilityAddTraits(selected ? .isSelected : [])
                .animation(.easeOut(duration: 0.15), value: selected)
            }
        }
    }
}

/// Puts the icon after the text, as in the design ("التالي ←").
struct TrailingIconLabelStyle: LabelStyle {
    func makeBody(configuration: Configuration) -> some View {
        HStack(spacing: 10) {
            configuration.title
            configuration.icon
        }
    }
}

#Preview(traits: .landscapeLeft) {
    RegistrationView(profile: ChildProfile(), onNext: {})
        .environment(\.layoutDirection, .rightToLeft)
        .environment(\.locale, Locale(identifier: "ar"))
}
