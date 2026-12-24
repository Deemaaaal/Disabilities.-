import SwiftUI

struct SettingsView: View {
    @Environment(ChildProfile.self) private var profile
    @State private var viewModel = SettingsViewModel()

    var onSelect: (SettingsDestination) -> Void = { _ in }

    var body: some View {
        VStack(spacing: 0) {
            ProfilePhotoHeader {
                PhotoCircle(image: profile.photo.map(Image.init(uiImage:)))
                    .accessibilityLabel(profile.name.isEmpty ? "صورة الطفل" : "صورة \(profile.name)")
            }

            VStack(spacing: 22) {
                ForEach(viewModel.items) { item in
                    row(item)
                }
            }
            .frame(maxWidth: 750)
            .padding(.horizontal, 32)
            .padding(.top, 128)

            Spacer(minLength: 0)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color.white)
        .ignoresSafeArea(edges: .top)
        .environment(\.layoutDirection, .rightToLeft)
        .preferredColorScheme(.light)
    }

    private func row(_ item: SettingsItem) -> some View {
        Button {
            onSelect(item.id)
        } label: {
            HStack(spacing: 18) {
                Image(systemName: item.icon)
                    .font(.system(size: 34))
                    .foregroundStyle(Color.appGreen)
                    .frame(width: 48)
                Text(item.title)
                    .font(.system(size: 18, weight: .bold))
                    .foregroundStyle(Color.appInk)
                Spacer()
            }
            .padding(.horizontal, 24)
            .frame(height: 72)
            .frame(maxWidth: .infinity)
            .background(Color.appGray, in: RoundedRectangle(cornerRadius: 20))
            .contentShape(RoundedRectangle(cornerRadius: 20))
        }
        .buttonStyle(.plain)
    }
}

#Preview {
    SettingsView()
        .environment(ChildProfile())
}
