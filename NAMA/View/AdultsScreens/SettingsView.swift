import SwiftUI

struct SettingsView: View {
    @Environment(ChildProfile.self) private var profile
    private let viewModel = SettingsViewModel()
    var onSelect: (SettingsDestination) -> Void = { _ in }

    var body: some View {
        ScrollView {
            PatternHeader { PhotoRing(photo: profile.photo) }

            VStack(spacing: 22) {
                ForEach(viewModel.items) { item in row(item) }
            }
            .frame(maxWidth: 750)
            .padding(.horizontal, 32)
            .padding(.top, 80)
        }
        .scrollBounceBehavior(.basedOnSize)
        .ignoresSafeArea(edges: .top)
    }

    private func row(_ item: SettingsItem) -> some View {
        Button { onSelect(item.id) } label: {
            HStack(spacing: 18) {
                Image(systemName: item.icon)
                    .font(.title)
                    .foregroundStyle(Color.appGreen)
                    .frame(width: 48)
                Text(item.title).font(.heading).foregroundStyle(Color.appInk)
                Spacer()
            }
            .padding(.horizontal, 24)
            .frame(minHeight: 72)
            .background(Color.appGray, in: .rect(cornerRadius: 20))
        }
        .buttonStyle(.plain)
    }
}

#Preview {
    SettingsView().environment(ChildProfile())
}
